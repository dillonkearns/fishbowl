// Browser features the Elm app asks for through its one port, `toPhone`.
exports.init = async function init(app) {
  let audio = null;
  let lock = null;
  let wantAwake = false;

  // iPhones only allow sound after a touch, so get it ready on the first one.
  const readyAudio = () => {
    const Audio = window.AudioContext || window.webkitAudioContext;
    if (!Audio) return;
    audio = audio || new Audio();
    if (audio.state !== "running") audio.resume().catch(() => {});
  };
  window.addEventListener("pointerup", readyAudio);

  // Two low blurts: time's up, even if nobody is looking at a screen.
  const buzz = () => {
    if (!audio || audio.state !== "running") return;
    [0, 0.28].forEach((delay) => {
      const at = audio.currentTime + delay;
      const tone = audio.createOscillator();
      const volume = audio.createGain();
      tone.type = "sawtooth";
      tone.frequency.setValueAtTime(196, at);
      tone.frequency.linearRampToValueAtTime(147, at + 0.22);
      volume.gain.setValueAtTime(0.0001, at);
      volume.gain.exponentialRampToValueAtTime(0.35, at + 0.02);
      volume.gain.exponentialRampToValueAtTime(0.0001, at + 0.24);
      tone.connect(volume).connect(audio.destination);
      tone.start(at);
      tone.stop(at + 0.25);
    });
  };

  const updateLock = async () => {
    if (!("wakeLock" in navigator)) return;
    try {
      if (wantAwake && !lock && document.visibilityState === "visible") {
        lock = await navigator.wakeLock.request("screen");
        lock.addEventListener("release", () => (lock = null));
      } else if (!wantAwake && lock) {
        await lock.release();
      }
    } catch (_) {
      lock = null;
    }
  };
  document.addEventListener("visibilitychange", updateLock);
  window.addEventListener("pointerup", updateLock);

  const share = async (url) => {
    try {
      if (navigator.share) return await navigator.share({ title: "Fishbowl", url });
      await navigator.clipboard.writeText(url);
    } catch (_) {
      // Closing the share sheet is not a problem.
    }
  };

  if (!app.ports || !app.ports.toPhone) return;
  app.ports.toPhone.subscribe((message) => {
    if (message.do === "awake") {
      wantAwake = message.on;
      updateLock();
    } else if (message.do === "buzz") {
      buzz();
    } else if (message.do === "share") {
      share(message.url);
    }
  });
};

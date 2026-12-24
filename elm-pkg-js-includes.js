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

  // Everything below is made on the spot, so there are no sound files to load.
  // Times are in seconds, from the moment the sound starts.
  let out = null;

  const speakers = () => {
    if (!out || out.context !== audio) {
      // Several people can be loud at once; this keeps it from crackling.
      const limiter = audio.createDynamicsCompressor();
      out = audio.createGain();
      out.gain.value = 0.8;
      out.connect(limiter).connect(audio.destination);
    }
    return out;
  };

  const envelope = (at, length, loud, attack) => {
    const volume = audio.createGain();
    volume.gain.setValueAtTime(0.0001, at);
    volume.gain.exponentialRampToValueAtTime(loud, at + Math.min(attack, length / 2));
    // A quick start is something struck, so it rings away. Anything slower is sung
    // or blown, so it holds before it fades.
    if (attack > 0.01) volume.gain.setValueAtTime(loud, at + Math.max(length * 0.65, Math.min(attack, length / 2)));
    volume.gain.exponentialRampToValueAtTime(0.0001, at + length);
    volume.connect(speakers());
    return volume;
  };

  // One note. `hz` is a pitch, or a list of pitches to slide through.
  const note = (start, from, length, hz, options = {}) => {
    const { wave = "sine", loud = 0.3, attack = 0.02, wobble = 0, wobbleHz = 6, muffle = 0 } = options;
    const at = start + from;
    const pitches = [].concat(hz);
    const tone = audio.createOscillator();
    tone.type = wave;
    tone.frequency.setValueAtTime(pitches[0], at);
    pitches.slice(1).forEach((pitch, i) => {
      tone.frequency.exponentialRampToValueAtTime(pitch, at + (length * (i + 1)) / (pitches.length - 1));
    });
    if (wobble) {
      const lfo = audio.createOscillator();
      const depth = audio.createGain();
      lfo.frequency.value = wobbleHz;
      depth.gain.value = wobble;
      lfo.connect(depth).connect(tone.frequency);
      lfo.start(at);
      lfo.stop(at + length);
    }
    let end = tone;
    if (muffle) {
      const filter = audio.createBiquadFilter();
      filter.type = "lowpass";
      filter.frequency.value = muffle;
      end = tone.connect(filter);
    }
    end.connect(envelope(at, length, loud, attack));
    tone.start(at);
    tone.stop(at + length + 0.02);
  };

  // A breath of air: shushes, splashes, brushes and drums.
  const hiss = (start, from, length, hz, options = {}) => {
    const { loud = 0.3, attack = 0.02, sharp = 1 } = options;
    const at = start + from;
    const pitches = [].concat(hz);
    const samples = audio.createBuffer(1, Math.ceil(audio.sampleRate * length), audio.sampleRate);
    const data = samples.getChannelData(0);
    for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
    const air = audio.createBufferSource();
    air.buffer = samples;
    const filter = audio.createBiquadFilter();
    filter.type = "bandpass";
    filter.Q.value = sharp;
    filter.frequency.setValueAtTime(pitches[0], at);
    pitches.slice(1).forEach((pitch, i) => {
      filter.frequency.exponentialRampToValueAtTime(pitch, at + (length * (i + 1)) / (pitches.length - 1));
    });
    air.connect(filter).connect(envelope(at, length, loud, attack));
    air.start(at);
  };

  const pluck = (t, from, hz, loud = 0.3) => note(t, from, 0.5, hz, { wave: "triangle", loud, attack: 0.004 });
  const bloop = (t, from, hz = 420, loud = 0.35) => note(t, from, 0.11, [hz, hz * 2.1], { loud, attack: 0.008 });

  // One for each creature, in the order they have in Creature.elm.
  const voices = [
    // Goldfish, the librarian: a shush and one disapproving bloop
    (t) => { hiss(t, 0, 0.55, [3200, 4600], { loud: 0.5, attack: 0.12 }); bloop(t, 0.68, 300); },
    // Pufferfish, the gentleman: puffs up, then ahem
    (t) => { note(t, 0, 0.42, [160, 520], { wave: "triangle", loud: 0.35 }); note(t, 0.5, 0.12, [230, 190], { wave: "sawtooth", muffle: 900, loud: 0.4 }); note(t, 0.66, 0.24, [260, 170], { wave: "sawtooth", muffle: 900, loud: 0.4 }); },
    // Octopus, the painter: three brush strokes and a sigh
    (t) => { [0, 0.16, 0.32].forEach((d, i) => hiss(t, d, 0.15, i % 2 ? [2600, 900] : [900, 2600], { loud: 0.45 })); note(t, 0.52, 0.55, [520, 230], { wave: "triangle", loud: 0.3, attack: 0.08 }); },
    // Jellyfish, not ready for visitors: a wobbly eek
    (t) => note(t, 0, 0.8, [480, 980, 620], { loud: 0.45, wobble: 60, wobbleHz: 11 }),
    // Seahorse, the rodeo veteran: a whinny
    (t) => note(t, 0, 0.85, [1050, 1250, 420], { wave: "sawtooth", muffle: 2400, loud: 0.42, wobble: 90, wobbleHz: 15 }),
    // Sea turtle, retired: a snore and a whistle
    (t) => { note(t, 0, 0.6, [150, 210], { wave: "sawtooth", muffle: 700, loud: 0.5, attack: 0.2, wobble: 26, wobbleHz: 24 }); note(t, 0.68, 0.5, [1500, 900], { loud: 0.16, attack: 0.1 }); },
    // Manta ray, the flying ace: a propeller going past
    (t) => note(t, 0, 0.95, [210, 330, 150], { wave: "sawtooth", muffle: 1300, loud: 0.42, attack: 0.3, wobble: 60, wobbleHz: 30 }),
    // Whale shark, the fisherman: a long low call
    (t) => note(t, 0, 1.1, [190, 340, 170], { wave: "triangle", loud: 0.5, attack: 0.2, wobble: 5 }),
    // Orca, the tenor: figaro
    (t) => { [[0, 0.14, 392], [0.16, 0.14, 494], [0.32, 0.75, 587]].forEach(([d, l, hz]) => { note(t, d, l, hz, { wave: "sawtooth", muffle: 1900, loud: 0.3, wobble: l > 0.5 ? 13 : 0 }); }); },
    // Crab, undefeated: ding ding, two punches
    (t) => { [0, 0.17].forEach((d) => { note(t, d, 0.4, 1320, { wave: "triangle", loud: 0.25, attack: 0.003 }); note(t, d, 0.3, 2210, { loud: 0.12, attack: 0.003 }); }); [0.5, 0.68].forEach((d) => { note(t, d, 0.13, [260, 90], { loud: 0.6, attack: 0.004 }); hiss(t, d, 0.07, 900, { loud: 0.5, attack: 0.003 }); }); },
    // Sea star, the Elvis act: uh-huh-huh
    (t) => { [[0, 0.16, [180, 205]], [0.22, 0.16, [205, 185]], [0.44, 0.45, [220, 150]]].forEach(([d, l, hz]) => note(t, d, l, hz, { wave: "sawtooth", muffle: 850, loud: 0.5, wobble: 7, wobbleHz: 7 })); },
    // Axolotl, on holiday: steel drums
    (t) => [523, 659, 784, 659, 880].forEach((hz, i) => { pluck(t, i * 0.12, hz, 0.28); note(t, i * 0.12, 0.2, hz * 2, { loud: 0.1, attack: 0.003 }); }),
    // Sea otter, the captain: a ship's horn, twice
    (t) => [[0, 0.24], [0.32, 0.65]].forEach(([d, l]) => [196, 247].forEach((hz) => note(t, d, l, hz, { wave: "sawtooth", muffle: 1000, loud: 0.28, attack: 0.05 }))),
    // Penguin, the cold one: teeth chattering, then a honk
    (t) => { for (let i = 0; i < 9; i++) hiss(t, i * 0.055, 0.03, 3600, { loud: 0.6, attack: 0.002, sharp: 4 }); note(t, 0.58, 0.28, [330, 300], { wave: "square", muffle: 1300, loud: 0.26 }); },
    // Narwhal, the birthday boy: a party blower
    (t) => { note(t, 0, 0.6, [320, 640, 680], { wave: "square", muffle: 2200, loud: 0.26, wobble: 40, wobbleHz: 34 }); note(t, 0.64, 0.24, [600, 260], { wave: "square", muffle: 1800, loud: 0.2 }); },
    // Anglerfish, the headline act: ta-da
    (t) => [[0, 0.13], [0.17, 0.75]].forEach(([d, l]) => [349, 440, 523, 698].forEach((hz) => note(t, d, l, hz, { wave: "sawtooth", muffle: 2600, loud: 0.15, attack: 0.012 }))),
    // Humuhumu: a ukulele, tuned
    (t) => { [392, 262, 330, 440].forEach((hz, i) => pluck(t, i * 0.13, hz)); [392, 262, 330, 440].forEach((hz, i) => pluck(t, 0.6 + i * 0.022, hz, 0.24)); },
    // Monk seal, brain freeze: arf, arf, brrr
    (t) => { [0, 0.2].forEach((d) => note(t, d, 0.15, [300, 470, 260], { wave: "sawtooth", muffle: 1500, loud: 0.45 })); note(t, 0.44, 0.5, [430, 340], { wave: "triangle", loud: 0.35, wobble: 70, wobbleHz: 22 }); },
    // Walrus, asked for the week off: ho, ho, hooo
    (t) => [[0, 0.17], [0.23, 0.17], [0.46, 0.5]].forEach(([d, l]) => note(t, d, l, [215, 150], { wave: "sawtooth", muffle: 760, loud: 0.6, attack: 0.03 })),
  ];

  const sounds = {
    voice: (t, { creature, wait }) => voices[creature % voices.length](t + (wait || 0) / 1000),
    // The answer surfaces, then its writer speaks up.
    reveal: (t, { creature }) => { [0, 0.09, 0.18].forEach((d, i) => bloop(t, d, 300 + i * 130)); voices[creature % voices.length](t + 0.45); },
    pop: (t) => bloop(t, 0, 460, 0.8),
    tick: (t) => note(t, 0, 0.07, [880, 700], { wave: "triangle", loud: 0.8, attack: 0.003 }),
    splash: (t) => { hiss(t, 0, 0.75, [2600, 480], { loud: 0.7, attack: 0.01, sharp: 0.6 }); [0.18, 0.3, 0.38, 0.52, 0.66].forEach((d, i) => bloop(t, d, 340 + ((i * 170) % 420), 0.3)); },
    // Two low blurts: time's up, even if nobody is looking at a screen.
    buzz: (t) => [0, 0.28].forEach((d) => note(t, d, 0.24, [196, 147], { wave: "sawtooth", loud: 0.45 })),
    // A bubbling drum roll while the scores count up, then a fanfare. The count
    // lasts as long as lengthMs in Finale.elm.
    finale: (t) => {
      const roll = 2.6;
      for (let d = 0; d < roll - 0.35; d += 0.075) {
        const along = d / roll;
        hiss(t, d, 0.06, 420 + along * 500, { loud: 0.1 + along * 0.3, attack: 0.003 });
        if (Math.round(d / 0.075) % 3 === 0) bloop(t, d, 240 + along * 520, 0.1 + along * 0.14);
      }
      [[0, 0.13, [523]], [0.15, 0.13, [523]], [0.3, 0.13, [523]], [0.45, 0.34, [523, 659]], [0.8, 0.2, [587, 698]], [1.02, 1.1, [523, 659, 784, 1047]]]
        .forEach(([d, l, chord]) => chord.forEach((hz) => note(t, roll + d, l, hz, { wave: "sawtooth", muffle: 2800, loud: 0.34 / Math.sqrt(chord.length + 1), attack: 0.012 })));
      hiss(t, roll + 1.02, 0.9, [5200, 2600], { loud: 0.22, attack: 0.01, sharp: 0.5 });
    },
  };

  const play = (message) => {
    if (!audio || audio.state !== "running" || !sounds[message.name]) return;
    sounds[message.name](audio.currentTime + 0.02, message);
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
      if (navigator.share) return await navigator.share({ title: "Yarrcade", url });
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
    } else if (message.do === "sound") {
      play(message);
    } else if (message.do === "share") {
      share(message.url);
    }
  });
};

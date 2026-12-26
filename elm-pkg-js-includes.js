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
    const { wave = "sine", attack = 0.02, wobble = 0, wobbleHz = 6, muffle = 0 } = options;
    // Buzzy waves and held notes sound far louder than a plop, so they sit lower.
    const reedy = wave === "sawtooth" || wave === "square";
    const loud = (options.loud || 0.3) * (reedy ? 0.42 : attack > 0.01 ? 0.65 : 1);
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
      filter.frequency.value = muffle * 0.8;
      end = tone.connect(filter);
    }
    end.connect(envelope(at, length, loud, attack));
    tone.start(at);
    tone.stop(at + length + 0.02);
  };

  // A breath of air: shushes, splashes, brushes and drums.
  const hiss = (start, from, length, hz, options = {}) => {
    const { attack = 0.02, sharp = 1 } = options;
    const loud = (options.loud || 0.3) * 0.6;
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

  // A soft mallet on wood: warm, and gone quickly at the top.
  const mallet = (t, from, hz, loud = 0.3) => {
    note(t, from, 1.1, hz, { loud, attack: 0.006 });
    note(t, from, 0.12, hz * 4, { loud: loud * 0.12, attack: 0.004 });
  };

  // One for each creature, in the order they have in Creature.elm.
  const voices = [
    // Goldfish, the librarian: a shush and one disapproving bloop
    (t) => { hiss(t, 0, 0.55, [3200, 4600], { loud: 0.5, attack: 0.12 }); bloop(t, 0.68, 300); },
    // Pufferfish, the gentleman: puffs up, then ahem
    (t) => { note(t, 0, 0.42, [160, 520], { wave: "triangle", loud: 0.35 }); note(t, 0.5, 0.12, [230, 190], { wave: "sawtooth", muffle: 900, loud: 0.4 }); note(t, 0.66, 0.24, [260, 170], { wave: "sawtooth", muffle: 900, loud: 0.4 }); },
    // Octopus, the painter: three brush strokes and a sigh
    (t) => { [0, 0.16, 0.32].forEach((d, i) => hiss(t, d, 0.15, i % 2 ? [2600, 900] : [900, 2600], { loud: 0.45 })); note(t, 0.52, 0.55, [520, 230], { wave: "triangle", loud: 0.3, attack: 0.08 }); },
    // Jellyfish, not ready for visitors: a wobbly eek
    (t) => note(t, 0, 0.8, [480, 980, 620], { loud: 0.27, wobble: 60, wobbleHz: 11 }),
    // Seahorse, the rodeo veteran: a whinny
    (t) => note(t, 0, 0.85, [1050, 1250, 420], { wave: "sawtooth", muffle: 2400, loud: 0.42, wobble: 90, wobbleHz: 15 }),
    // Sea turtle, retired: a snore and a whistle
    (t) => { note(t, 0, 0.6, [150, 210], { wave: "sawtooth", muffle: 700, loud: 0.5, attack: 0.2, wobble: 26, wobbleHz: 24 }); note(t, 0.68, 0.5, [1500, 900], { loud: 0.16, attack: 0.1 }); },
    // Manta ray, the flying ace: a propeller going past
    (t) => note(t, 0, 0.95, [210, 330, 150], { wave: "sawtooth", muffle: 1300, loud: 0.42, attack: 0.3, wobble: 60, wobbleHz: 30 }),
    // Whale shark, the fisherman: a long low call
    (t) => note(t, 0, 1.1, [190, 340, 170], { wave: "triangle", loud: 0.36, attack: 0.2, wobble: 5 }),
    // Orca, the tenor: figaro
    (t) => { [[0, 0.14, 392], [0.16, 0.14, 494], [0.32, 0.75, 587]].forEach(([d, l, hz]) => { note(t, d, l, hz, { wave: "sawtooth", muffle: 1900, loud: 0.3, wobble: l > 0.5 ? 13 : 0 }); }); },
    // Crab, undefeated: ding ding, two punches
    (t) => { [0, 0.17].forEach((d) => { note(t, d, 0.4, 1320, { wave: "triangle", loud: 0.25, attack: 0.003 }); note(t, d, 0.3, 2210, { loud: 0.12, attack: 0.003 }); }); [0.5, 0.68].forEach((d) => { note(t, d, 0.13, [260, 90], { loud: 0.4, attack: 0.004 }); hiss(t, d, 0.07, 900, { loud: 0.5, attack: 0.003 }); }); },
    // Sea star, the Elvis act: uh-huh-huh
    (t) => { [[0, 0.16, [180, 205]], [0.22, 0.16, [205, 185]], [0.44, 0.45, [220, 150]]].forEach(([d, l, hz]) => note(t, d, l, hz, { wave: "sawtooth", muffle: 850, loud: 0.5, wobble: 7, wobbleHz: 7 })); },
    // Axolotl, on holiday: steel drums
    (t) => [523, 659, 784, 659, 880].forEach((hz, i) => { pluck(t, i * 0.12, hz, 0.28); note(t, i * 0.12, 0.2, hz * 2, { loud: 0.1, attack: 0.003 }); }),
    // Sea otter, the commodore: a small, far-off ship's horn, twice
    (t) => [[0, 0.24], [0.32, 0.6]].forEach(([d, l]) => [196, 294].forEach((hz) => note(t, d, l, hz, { wave: "triangle", loud: 0.24, attack: 0.06 }))),
    // Penguin, the cold one: teeth chattering, then a honk
    (t) => { for (let i = 0; i < 9; i++) hiss(t, i * 0.055, 0.03, 3600, { loud: 0.6, attack: 0.002, sharp: 4 }); note(t, 0.58, 0.28, [330, 300], { wave: "square", muffle: 1300, loud: 0.26 }); },
    // Narwhal, the birthday boy: a party blower, unrolling and curling up
    (t) => { note(t, 0, 0.5, [320, 620], { wave: "triangle", loud: 0.3, wobble: 28, wobbleHz: 30 }); note(t, 0.52, 0.22, [600, 280], { wave: "triangle", loud: 0.22 }); },
    // Anglerfish, the headline act: a slinky lounge chord
    (t) => [175, 262, 330, 415, 494].forEach((hz, i) => mallet(t, i * 0.07, hz, 0.24)),
    // Humuhumu: a ukulele, tuned
    (t) => { [392, 262, 330, 440].forEach((hz, i) => pluck(t, i * 0.13, hz)); [392, 262, 330, 440].forEach((hz, i) => pluck(t, 0.6 + i * 0.022, hz, 0.24)); },
    // Monk seal, brain freeze: arf, arf, brrr
    (t) => { [0, 0.2].forEach((d) => note(t, d, 0.15, [300, 470, 260], { wave: "sawtooth", muffle: 1500, loud: 0.45 })); note(t, 0.44, 0.5, [430, 340], { wave: "triangle", loud: 0.35, wobble: 70, wobbleHz: 22 }); },
    // Walrus, asked for the week off: ho, ho, hooo
    (t) => [[0, 0.17], [0.23, 0.17], [0.46, 0.5]].forEach(([d, l]) => note(t, d, l, [215, 150], { wave: "sawtooth", muffle: 760, loud: 0.6, attack: 0.03 })),
    // Parrotfish, the pirate and the parrot: two squawks, then arrr
    (t) => { [0, 0.17].forEach((d) => note(t, d, 0.13, [900, 1500, 760], { wave: "sawtooth", muffle: 2800, loud: 0.32, wobble: 120, wobbleHz: 38 })); note(t, 0.4, 0.65, [170, 230, 140], { wave: "sawtooth", muffle: 900, loud: 0.55, attack: 0.05, wobble: 22, wobbleHz: 26 }); },
  ];

  const sounds = {
    voice: (t, { creature, wait }) => voices[creature % voices.length](t + (wait || 0) / 1000),
    // The answer surfaces, its writer pops up and speaks, then the name and the
    // seal are slapped on. The waits match .sign in ThingsStyle.elm.
    reveal: (t, { creature }) => {
      [0, 0.09, 0.18].forEach((d, i) => bloop(t, d, 300 + i * 130));
      voices[creature % voices.length](t + 0.45);
      note(t, 1.22, 0.09, [300, 170], { loud: 0.45, attack: 0.004 });
      note(t, 1.76, 0.16, [210, 85], { loud: 0.7, attack: 0.004 });
      hiss(t, 1.76, 0.07, [1500, 700], { loud: 0.3, attack: 0.003, sharp: 0.6 });
    },
    pop: (t) => bloop(t, 0, 460, 0.8),
    tick: (t) => note(t, 0, 0.07, [640, 520], { loud: 0.4, attack: 0.004 }),
    splash: (t) => { hiss(t, 0, 0.75, [2600, 480], { loud: 0.7, attack: 0.01, sharp: 0.6 }); [0.18, 0.3, 0.38, 0.52, 0.66].forEach((d, i) => bloop(t, d, 340 + ((i * 170) % 420), 0.3)); },
    // Time's up: the last of the water goes down the plughole. Each plop is the
    // same kind as a guessed word's, but falling.
    timesUp: (t) => [620, 500, 390, 290].forEach((hz, i) => note(t, i * 0.15, 0.17, [hz, hz * 0.55], { loud: 0.48, attack: 0.008 })),
    // Deep Down: over the side with a gulp, then a trail of bubbles.
    plunge: (t) => {
      hiss(t, 0, 0.4, [1800, 420], { loud: 0.4, attack: 0.01, sharp: 0.6 });
      note(t, 0.02, 0.5, [420, 110], { loud: 0.5, attack: 0.02 });
      note(t, 0.32, 0.4, [520, 160], { loud: 0.36, attack: 0.02 });
      [0.55, 0.71, 0.85, 1.05].forEach((d, i) => bloop(t, d, 180 + i * 50, 0.28));
    },
    click: (t) => note(t, 0, 0.09, [620, 420], { loud: 0.45, attack: 0.004 }),
    nope: (t) => note(t, 0, 0.35, [260, 200], { loud: 0.4, attack: 0.02 }),
    found: (t, { perfect }) => perfect
      ? [262, 330, 392, 523].forEach((hz, i) => mallet(t, i * 0.09, hz, 0.24))
      : [330, 392].forEach((hz, i) => mallet(t, i * 0.12, hz, 0.24)),
    // The race between turns: each point is a push through the water, a little
    // higher than the one before.
    surge: (t, { step }) => {
      const hz = 230 * Math.pow(1.09, Math.min(step, 14));
      hiss(t, 0, 0.22, [700, 1700], { loud: 0.3, attack: 0.02, sharp: 0.7 });
      bloop(t, 0.02, hz, 0.42);
    },
    // A new team in front: a big wave, and both ships' horns.
    takesTheLead: (t) => {
      hiss(t, 0, 1.1, [400, 2400, 500], { loud: 0.6, attack: 0.18, sharp: 0.6 });
      [[0.1, 0.2], [0.38, 0.75]].forEach(([d, l]) => [175, 262, 349].forEach((hz) => note(t, d, l, hz, { wave: "triangle", loud: 0.26, attack: 0.05 })));
      [0.5, 0.62, 0.78].forEach((d, i) => bloop(t, d, 380 + i * 110, 0.26));
    },
    settles: (t) => { [262, 330].forEach((hz, i) => mallet(t, i * 0.12, hz, 0.24)); hiss(t, 0, 0.6, [900, 400], { loud: 0.2, attack: 0.1, sharp: 0.6 }); },
    // Bubbles rise faster and higher while the scores count up, then one loose,
    // warm chord and a plop. No tune and no brass. The count lasts as long as
    // lengthMs in Finale.elm.
    finale: (t) => {
      const count = 2.6;
      let from = 0;
      while (from < count - 0.25) {
        const along = from / count;
        bloop(t, from, 260 + along * 420 + Math.random() * 60, 0.22 + along * 0.2);
        from += 0.26 - along * 0.15;
      }
      [131, 196, 262, 330, 392, 440, 587].forEach((hz, i) => mallet(t, count + i * 0.065, hz, 0.19));
      [330, 440].forEach((hz, i) => mallet(t, count + 0.75 + i * 0.16, hz, 0.16));
      bloop(t, count + 1.25, 420, 0.45);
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

  // Some people have asked their phone to keep still.
  const still = window.matchMedia("(prefers-reduced-motion: reduce)");
  const tellStill = () => {
    if (app.ports && app.ports.fromPhone) app.ports.fromPhone.send({ keepStill: still.matches });
  };
  still.addEventListener("change", tellStill);

  if (!app.ports || !app.ports.toPhone) return;
  app.ports.toPhone.subscribe((message) => {
    if (message.do === "awake") {
      // The app misses anything said before it has started, so it's told here,
      // each time a room arrives.
      tellStill();
      wantAwake = message.on;
      updateLock();
    } else if (message.do === "sound") {
      play(message);
    } else if (message.do === "share") {
      share(message.url);
    }
  });
};

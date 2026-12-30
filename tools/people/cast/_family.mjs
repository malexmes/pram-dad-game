// Six families. The player picks a face from pictures, never from a label, and the baby matches unless they choose otherwise. Nobody real is behind any of them.
export const FAMILY = {
  a: { race: { caucasian: 1 }, tone: 0xdba78a, baby: 0xe9b79c, hair: 0x5b3f29, babyHair: 0x8a6444, eyes: 0x4a5a3a, babyEyes: 0x3d5468, seed: 61, stubble: .9, red: .6 },
  b: { race: { african: 1 }, tone: 0x6a4431, baby: 0x7d533c, hair: 0x15100d, babyHair: 0x1a1411, eyes: 0x24140c, babyEyes: 0x2c1a10, seed: 14, stubble: .7, red: .15 },
  c: { race: { caucasian: .75, asian: .25 }, tone: 0x9c6a47, baby: 0xae7c58, hair: 0x17110e, babyHair: 0x1e1612, eyes: 0x2a180e, babyEyes: 0x33200f, seed: 52, stubble: 1, red: .25 },
  d: { race: { asian: 1 }, tone: 0xd9ad88, baby: 0xe8c09e, hair: 0x15110f, babyHair: 0x1d1714, eyes: 0x24150c, babyEyes: 0x2c1b10, seed: 27, stubble: .35, red: .35 },
  e: { race: { caucasian: 1 }, tone: 0xbd8a66, baby: 0xcf9f7c, hair: 0x1f1611, babyHair: 0x2c2019, eyes: 0x3a2514, babyEyes: 0x40291a, seed: 73, stubble: 1, red: .35 },
  f: { race: { african: .5, caucasian: .5 }, tone: 0xa0704e, baby: 0xb5845f, hair: 0x20160f, babyHair: 0x33241a, eyes: 0x38230f, babyEyes: 0x40290f, seed: 35, stubble: .8, red: .25 },
};
const CUT = { // hair and beard, as different as the dads in any playground
  a: (p, k) => [k.cap(p, { thick: .017, side: .009, clump: .6, quiff: .010, recede: .3 }), k.beard(p, { thick: .009 })],
  b: (p, k) => [k.cap(p, { thick: .007, side: .003, curl: .0018, recede: .25, burn: -.02 }), k.beard(p, { thick: .006 })],
  c: (p, k) => [k.cap(p, { thick: .022, side: .010, clump: .5, quiff: .008, part: .03 }), k.beard(p, { thick: .008 })],
  d: (p, k) => [k.cap(p, { thick: .024, side: .010, clump: .5, quiff: .006, part: -.028 })],
  e: (p, k) => [k.cap(p, { thick: .012, side: .005, clump: .4, recede: .55 }), k.beard(p, { thick: .010 })],
  f: (p, k) => [k.cap(p, { thick: .013, side: .004, curl: .0026, recede: .2 }), k.beard(p, { thick: .006 })],
};
// What his face does when she does something. The movements are the first one's (see native.mjs), so another face costs very little.
const U = 'expression/units/caucasian/', both = (n, v) => ({ [U + n.replace('*', 'left')]: v, [U + n.replace('*', 'right')]: v });
const FACE = {
  tired: { [U + 'mouth-corner-puller']: .35, 'eyebrows/eyebrows-angle-up': .25, 'mouth/mouth-angles-up': .5 },
  glad: { [U + 'mouth-corner-puller']: 1.1, [U + 'mouth-open']: .32, 'mouth/mouth-angles-up': .7, 'cheek/l-cheek-volume-incr': .5, 'cheek/r-cheek-volume-incr': .5, ...both('eye-*-slit', .35), ...both('eyebrows-*-up', .5) },
  wow: { [U + 'mouth-open']: .75, ...both('eye-*-opened-up', .9), ...both('eyebrows-*-up', 1), ...both('eyebrows-*-inner-up', .5) },
};
export const dad = (id, mood = 'tired') => { const F = FAMILY[id]; return { as: 'ped_man', seed: F.seed, tall: 1.8, body: { male: 1, age: 37, muscle: .45, weight: .60, race: F.race, face: FACE[mood] }, browUp: { glad: .004, wow: .010 }[mood] || 0, skin: { tone: F.tone, red: F.red, age: .25, tired: .9, stubble: F.stubble }, hairC: F.hair, eyes: F.eyes, hairline: { recede: .3 }, roots: 1, sole: .032,
  wear: (p, k) => { const s = k.shoes(p, { kind: 'trainer' }), t = k.trousers(p, { fit: .95, crop: .005 }), h = k.top(p, { slot: 'top', shirt: 1, pat: { kind: 'check', c: .35, size: .035 }, hemAt: .03 }), c1 = k.collar(p, h, { gap: .09 }), j = k.top(p, { slot: 'jacket', open: 1, layer: .009, fit: 1.3, sleeveless: 1, puff: .05, zip: 1, part: .035, hemAt: .055 }), c = k.collar(p, j, { stand: .038, fall: 0, gap: .75, slot: 'jacket' }); return [s, t, h, c1, j, c, ...CUT[id](p, k), k.bag(p, { slot: 'acc', side: -1, cross: true, size: [.36, .33, .1] }), ...(mood === 'tired' ? [] : [k.mouth(p, mood === 'wow' ? { teeth: .24, back: .022, wide: .82 } : { teeth: .55 })])]; } }; };

// The baby, cut at the size of a grown-up so that the tailors' measures hold, and shown much smaller. Nobody real is behind this face.
const U = 'expression/units/caucasian/', both = (n, v) => ({ [U + n.replace('*', 'left')]: v, [U + n.replace('*', 'right')]: v });
export const MOODS = { // small numbers: the shapes were made for a grown-up's head
  calm: { [U + 'mouth-corner-puller']: .10 },
  happy: { [U + 'mouth-corner-puller']: .32, 'mouth/mouth-angles-up': .25, 'cheek/l-cheek-volume-incr': .12, 'cheek/r-cheek-volume-incr': .12, ...both('eyebrows-*-up', .12) },
  crying: { [U + 'mouth-open']: .6, [U + 'mouth-depression']: .25, ...both('eye-*-closure', .7), ...both('eyebrows-*-inner-up', .4) },
  asleep: { ...both('eye-*-closure', .8), 'mouth/mouth-angles-up': .1 },
  amazed: { [U + 'mouth-open']: .2, ...both('eye-*-opened-up', .2), ...both('eyebrows-*-up', .35) },
};
export const baby = (mood, tone = 0xe9b79c, hair = 0x8a6444, race = { caucasian: 1 }, eyes = 0x3d5468) => ({ as: 'ped_young', seed: 7, tall: 1.75, body: { male: .5, age: 1, muscle: .5, weight: .7, race, face: { 'eyes/l-eye-height2-decr': 0, 'eyes/r-eye-height2-decr': 0, 'eyes/l-eye-scale-incr': .75, 'eyes/r-eye-scale-incr': .75, 'mouth/mouth-scale-horiz-decr': .15, 'mouth/mouth-lowerlip-volume-decr': .15, 'mouth/mouth-upperlip-volume-decr': .15, ...MOODS[mood] } }, skin: { tone, red: .35, age: 0 }, hairC: hair, eyes, shut: { asleep: 1, crying: .85 }[mood] || 0, browUp: { amazed: .010, happy: .004, crying: -.002 }[mood] || 0, roots: .3, sole: .02,
  wear: (p, k) => { const t = k.trousers(p, { fit: 1.2, fab: 'knit' }), h = k.top(p, { slot: 'top', fab: 'chunky', fit: 1.2, ribhem: 1, hemAt: .03 }); return [k.shoes(p, { kind: 'boot' }), t, h, ...k.hat(p, 'beanie', { slot: 'acc' })]; } });

// The same child, up on their feet: from about ten months, when the hat stays on for four seconds at most. Own hair, a jumper, dungaree-coloured trousers and first shoes.
const CROP = { a: { thick: .020, side: .014, clump: .5, quiff: .006 }, b: { thick: .016, side: .012, curl: .004 }, c: { thick: .024, side: .015, clump: .4, quiff: .006 }, d: { thick: .026, side: .015, clump: .4 }, e: { thick: .020, side: .014, clump: .5 }, f: { thick: .022, side: .016, curl: .005 } };
export const toddler = (id, mood, F) => ({ ...baby(mood, F.baby, F.babyHair, F.race, F.babyEyes), roots: .8,
  wear: (p, k) => { const t = k.trousers(p, { fit: 1.15, fab: 'knit' }), h = k.top(p, { slot: 'top', fab: 'chunky', fit: 1.15, ribhem: 1, hemAt: .03 }); return [k.shoes(p, { kind: 'boot' }), t, h, k.cap(p, CROP[id])]; } });

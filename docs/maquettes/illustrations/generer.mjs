// Dessine les illustrations de SANTÉ+ FASO (SVG), puis les convertit en images.
//   node generer.mjs            écrit les .svg de ce dossier
//   python convertir.py         les convertit dans app/assets/scenes et les icônes
// Personnages originaux, dessinés pour l'app : aucune image tierce.
import { writeFileSync } from 'node:fs';

const C = {
  teal: '#0E7262', tealD: '#0A5548', mint: '#BFE6DC', coral: '#F07F5F', coralD: '#D9623F',
  sun: '#FFC857', cream: '#FFF6EA', lilac: '#8E7CC9', lilacL: '#D9D0F5', sky: '#A9D5EE',
  white: '#FFFFFF', ink: '#17292B', leaf: '#4E9F7C', leafD: '#357A5D', terre: '#D98B5F', terreD: '#B96A40',
};
const SKIN = {
  deep: { base: '#6B3F2B', dark: '#54301F', cheek: '#C4573F' },
  brown: { base: '#85523A', dark: '#6A3F2B', cheek: '#D9684A' },
  warm: { base: '#9C6644', dark: '#7F5033', cheek: '#E2775A' },
};
const HAIR = '#231815';

// Pagnes tissés, inspirés des rayures du Faso Danfani.
const stripes = (id, bg, bands, w = 36, rot = 0) =>
  `<pattern id="${id}" width="${w}" height="${w}" patternUnits="userSpaceOnUse" patternTransform="rotate(${rot})"><rect width="${w}" height="${w}" fill="${bg}"/>${bands
    .map(([x, bw, c]) => `<rect x="${x}" width="${bw}" height="${w}" fill="${c}"/>`).join('')}</pattern>`;
const DEFS = `<defs>
${stripes('danTeal', C.teal, [[4, 5, C.sun], [13, 2, '#fff'], [20, 9, C.tealD]])}
${stripes('danCoral', C.coral, [[3, 4, '#FFE0B8'], [11, 8, C.coralD], [24, 3, C.teal]])}
${stripes('danSun', C.sun, [[4, 6, C.coral], [14, 2, '#fff'], [22, 7, '#F0A93A']])}
${stripes('danLilac', C.lilac, [[4, 5, C.lilacL], [15, 3, C.sun], [24, 6, '#7563B3']])}
${stripes('wrapSun', C.sun, [[4, 7, C.coral], [18, 4, C.teal]], 32, 58)}
${stripes('wrapTeal', C.teal, [[4, 6, C.sun], [17, 4, C.mint]], 32, -58)}
${stripes('wrapCoral', C.coral, [[4, 6, C.sun], [18, 5, '#FFE9D6']], 32, 58)}
<linearGradient id="tel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#DFF5EF"/><stop offset="1" stop-color="#FFF3E2"/></linearGradient>
</defs>`;

const heart = (x, y, s, fill, extra = '') =>
  `<path transform="translate(${x} ${y}) scale(${s})" d="M0 34C-46 2-40-32-18-34-8-35-2-28 0-22 2-28 8-35 18-34 40-32 46 2 0 34Z" fill="${fill}" ${extra}/>`;
const plus = (x, y, r, fill) =>
  `<path d="M${x - r * 0.32} ${y - r}h${r * 0.64}v${r * 0.68}h${r * 0.68}v${r * 0.64}h-${r * 0.68}v${r * 0.68}h-${r * 0.64}v-${r * 0.68}h-${r * 0.68}v-${r * 0.64}h${r * 0.68}z" fill="${fill}" stroke="${fill}" stroke-width="${r * 0.22}" stroke-linejoin="round"/>`;

/** Membre épais : manche, avant-bras et main. */
const arm = (sleeve, fore, hand, fill, skin, w = 40) =>
  `<path d="${fore}" fill="none" stroke="${skin.base}" stroke-width="${w * 0.62}" stroke-linecap="round" stroke-linejoin="round"/>` +
  (sleeve ? `<path d="${sleeve}" fill="none" stroke="${fill}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>` : '') +
  (hand ? `<circle cx="${hand[0]}" cy="${hand[1]}" r="${w * 0.4}" fill="${skin.base}"/>` : '');

function hair(type, o) {
  const cap = (c) => `<path d="M-39-58C-46-116 46-116 39-58 36-80 24-88 0-88-24-88-36-80-39-58Z" fill="${c}"/>`;
  switch (type) {
    case 'court': return cap(HAIR);
    case 'gris': return cap('#D9D5CF');
    case 'chignon': return `<circle cx="0" cy="-116" r="21" fill="${HAIR}"/>` + cap(HAIR);
    case 'couettes':
      return `<circle cx="-36" cy="-104" r="23" fill="${HAIR}"/><circle cx="36" cy="-104" r="23" fill="${HAIR}"/>${cap(HAIR)}` +
        `<circle cx="-26" cy="-93" r="6" fill="${C.sun}"/><circle cx="26" cy="-93" r="6" fill="${C.sun}"/>`;
    case 'foulard':
      return `<path d="M30-118C52-150 74-138 66-118 84-118 82-94 52-98Z" fill="${o.wrap}"/><path d="M34-116C48-126 58-122 60-114" stroke="#0002" stroke-width="3" fill="none"/>` +
        `<path d="M-42-70C-56-130-22-146 4-144 46-142 54-106 42-70 24-92-22-94-42-70Z" fill="${o.wrap}"/>` +
        `<path d="M-40-78C-20-102 22-100 41-76" stroke="#0002" stroke-width="4" fill="none"/>`;
    case 'bonnet':
      return `<path d="M-39-58C-42-72-40-86-36-98L36-98C40-86 42-72 39-58 35-76 24-82 0-82-24-82-35-76-39-58Z" fill="#D9D5CF"/>` +
        `<path d="M-38-80C-40-118-30-124 0-124 30-124 40-118 38-80 20-90-20-90-38-80Z" fill="${o.wrap}"/>`;
    default: return '';
  }
}

/** Personnage à mi-corps ; (x, y) est la base du cou. */
function person(o) {
  const { x, y, s = 1, skin = SKIN.brown, top = C.teal, tilt = 0, eyes = 'joie', behind = '', front = '' } = o;
  const eye = (cx) => eyes === 'joie'
    ? `<path d="M${cx - 8}-60q8-10 16 0" fill="none" stroke="${C.ink}" stroke-width="4" stroke-linecap="round"/>`
    : `<circle cx="${cx}" cy="-62" r="4.6" fill="${C.ink}"/><circle cx="${cx + 1.6}" cy="-63.6" r="1.5" fill="#fff"/>`;
  const beard = o.beard
    ? `<path d="M-39-60C-43-2 43-2 39-60 35-44 26-45 14-46 6-41-6-41-14-46-26-45-35-44-39-60Z" fill="${o.beard}"/>` : '';
  const glasses = o.glasses
    ? `<g fill="#ffffff33" stroke="${C.ink}" stroke-width="3"><circle cx="-16" cy="-61" r="12.5"/><circle cx="16" cy="-61" r="12.5"/><path d="M-4-62q4-4 8 0" fill="none"/></g>` : '';
  const earrings = o.earrings
    ? `<circle cx="-40" cy="-38" r="5" fill="${C.sun}"/><circle cx="40" cy="-38" r="5" fill="${C.sun}"/>` : '';
  return `<g transform="translate(${x} ${y}) scale(${s})">${behind}
<rect x="-17" y="-28" width="34" height="62" rx="15" fill="${skin.dark}"/>
<path d="M-100 330C-104 110-88 42-34 20-18 40 18 40 34 20 88 42 104 110 100 330Z" fill="${top}"/>
<path d="M-32 19C-16 42 16 42 32 19" fill="none" stroke="#ffffff88" stroke-width="5" stroke-linecap="round"/>
${o.over ?? ''}
<g transform="translate(0 15) rotate(${tilt} 0 -10)">
<circle cx="-38" cy="-54" r="9" fill="${skin.dark}"/><circle cx="38" cy="-54" r="9" fill="${skin.dark}"/>${earrings}
<path d="M-38-64C-38-104 38-104 38-64 38-34 20-14 0-14-20-14-38-34-38-64Z" fill="${skin.base}"/>
${beard}
<circle cx="-24" cy="-44" r="8" fill="${skin.cheek}" opacity=".45"/><circle cx="24" cy="-44" r="8" fill="${skin.cheek}" opacity=".45"/>
<path d="M-24-75q8-6 16-1M8-76q8-5 16 1" fill="none" stroke="${o.beard ?? HAIR}" stroke-width="3.4" stroke-linecap="round"/>
${eye(-16)}${eye(16)}${glasses}
<path d="M-4-49q4 4 8 0" fill="none" stroke="${skin.dark}" stroke-width="3.4" stroke-linecap="round"/>
<path d="M-12-38Q0-34 12-38 9-24 0-24-9-24-12-38Z" fill="#fff" stroke="${skin.dark}" stroke-width="2" stroke-linejoin="round"/>
${hair(o.hair, o)}
</g>${front}</g>`;
}

const leaf = (x, y, s, r, c = C.leaf) =>
  `<g transform="translate(${x} ${y}) rotate(${r}) scale(${s})"><path d="M0 0C-26-26-22-70 0-96 22-70 26-26 0 0Z" fill="${c}"/><path d="M0 0V-78" stroke="#ffffff55" stroke-width="3"/></g>`;
const plant = (x, y, s) => `<g transform="translate(${x} ${y}) scale(${s})">${leaf(0, 0, 1.1, 0, C.leafD)}${leaf(0, 0, 1, -38)}${leaf(0, 0, 1, 38)}${leaf(0, 0, 0.8, -70, C.leafD)}${leaf(0, 0, 0.8, 70, C.leafD)}<path d="M-30-6H30L22 46H-22Z" fill="${C.terre}"/><rect x="-34" y="-12" width="68" height="16" rx="6" fill="${C.terreD}"/></g>`;

const svg = (w, h, body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">${DEFS}${body}</svg>`;

// --- Personnages récurrents : la même famille revient d'un écran à l'autre. ---
const mamie = (o) => person({ skin: SKIN.brown, top: 'url(#danCoral)', hair: 'foulard', wrap: 'url(#wrapSun)', glasses: true, earrings: true, ...o });
const papi = (o) => person({ skin: SKIN.deep, top: 'url(#danSun)', hair: 'bonnet', wrap: C.teal, beard: '#E9E5DF', ...o });
const papa = (o) => person({ skin: SKIN.deep, top: C.sky, hair: 'court', eyes: 'ouverts', ...o });
const maman = (o) => person({ skin: SKIN.warm, top: 'url(#danTeal)', hair: 'foulard', wrap: 'url(#wrapCoral)', earrings: true, ...o });
const fille = (o) => person({ skin: SKIN.brown, top: C.sun, hair: 'couettes', eyes: 'ouverts', ...o });
const garcon = (o) => person({ skin: SKIN.deep, top: C.coral, hair: 'court', ...o });
const steth = `<path d="M-30 24C-34 78-16 98 0 98 16 98 34 78 30 24" fill="none" stroke="${C.ink}" stroke-width="6" stroke-linecap="round"/><path d="M0 98V126" stroke="${C.ink}" stroke-width="6"/><circle cx="0" cy="138" r="13" fill="${C.sun}" stroke="${C.ink}" stroke-width="5"/>`;
const soignante = (o) => person({ skin: SKIN.warm, top: C.white, hair: 'chignon', eyes: 'ouverts', ...o,
  over: `<path d="M-34 20C-22 60-10 74 0 84 10 74 22 60 34 20 18 40-18 40-34 20Z" fill="${C.teal}"/>${steth}` + (o.over ?? '') });

const S = SKIN;
const scenes = {};

scenes.famille = svg(720, 520,
  papa({ x: 285, y: 190, s: 1.2, tilt: 3 }) +
  maman({ x: 445, y: 205, s: 1.15, tilt: -4 }) +
  arm('M362 250C420 235 480 235 528 262', 'M528 262L534 274', [536, 282], C.sky, S.deep, 46) +
  mamie({ x: 135, y: 262, s: 1.12, tilt: 5 }) +
  papi({ x: 595, y: 262, s: 1.12, tilt: -5 }) +
  garcon({ x: 462, y: 372, s: 0.88, tilt: 5, top: C.lilac, over: heart(0, 92, 0.75, C.coral) + plus(0, 89, 10, '#fff') }) +
  fille({ x: 285, y: 362, s: 0.92, tilt: -4 }) +
  arm('M200 372C230 420 262 432 300 430', 'M300 430L330 428', [340, 428], C.coralD, S.brown, 42));

scenes.mamie = svg(520, 480,
  mamie({ x: 205, y: 215, s: 1.4, tilt: 6 }) +
  fille({ x: 372, y: 312, s: 1.08, tilt: -12 }) +
  arm('M120 330C140 430 230 448 330 432', 'M330 432L398 418', [410, 414], C.coralD, S.brown, 52));

scenes.soignante = svg(560, 480,
  papi({ x: 390, y: 262, s: 1.28, tilt: -5, eyes: 'ouverts' }) +
  soignante({ x: 185, y: 205, s: 1.35, tilt: 5 }) +
  `<path d="M100 300C84 380 110 430 170 440" fill="none" stroke="#E6ECEB" stroke-width="50" stroke-linecap="round"/>` +
  `<path d="M276 268C310 288 330 306 352 326" fill="none" stroke="#E6ECEB" stroke-width="48" stroke-linecap="round"/><circle cx="368" cy="340" r="20" fill="${S.warm.base}"/>` +
  `<g transform="rotate(-8 200 400)"><rect x="150" y="340" width="112" height="150" rx="14" fill="${C.coral}"/><rect x="162" y="358" width="88" height="130" rx="8" fill="#fff"/><rect x="184" y="330" width="44" height="20" rx="8" fill="${C.ink}"/><path d="M172 402h14l9-20 13 40 10-20h20" fill="none" stroke="${C.coral}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M174 440h64M174 458h44" stroke="${C.mint}" stroke-width="8" stroke-linecap="round"/></g>` +
  `<circle cx="172" cy="440" r="20" fill="${S.warm.base}"/>`);

const pilulier = (x, y, s) => `<g transform="translate(${x} ${y}) scale(${s})"><rect x="-150" y="-36" width="300" height="78" rx="20" fill="${C.teal}"/>` +
  ['L', 'M', 'M', 'J', 'V', 'S', 'D'].map((d, i) => `<rect x="${-140 + i * 40.6}" y="-26" width="36" height="56" rx="10" fill="${i < 3 ? '#EAF8F4' : C.mint}"/><circle cx="${-122 + i * 40.6}" cy="14" r="8" fill="${[C.coral, C.sun, C.lilac][i % 3]}"/><text x="${-122 + i * 40.6}" y="-4" font-family="Outfit,Arial" font-weight="700" font-size="17" text-anchor="middle" fill="${C.tealD}">${d}</text>`).join('') + `</g>`;
const flacon = (x, y, s) => `<g transform="translate(${x} ${y}) scale(${s})"><rect x="-24" y="-92" width="48" height="26" rx="7" fill="#fff"/><path d="M-20-66H20V-54C20-44 38-40 38-22V44C38 54 32 60 22 60H-22C-32 60-38 54-38 44V-22C-38-40-20-44-20-54Z" fill="${C.coral}"/><rect x="-38" y="-16" width="76" height="50" fill="#fff"/>${plus(0, 9, 15, C.teal)}</g>`;

scenes.medicaments = svg(560, 480,
  maman({ x: 280, y: 215, s: 1.42, tilt: -3, eyes: 'ouverts' }) +
  flacon(478, 404, 1.15) +
  arm('M160 330C150 400 170 430 196 434', 'M196 434L214 432', null, C.tealD, S.warm, 52) +
  arm('M400 330C410 400 392 430 366 434', 'M366 434L348 432', null, C.tealD, S.warm, 52) +
  pilulier(280, 418, 1.02) +
  `<circle cx="150" cy="430" r="20" fill="${S.warm.base}"/><circle cx="410" cy="430" r="20" fill="${S.warm.base}"/>`);

const phone = (x, y, s, r, inner) => `<g transform="translate(${x} ${y}) rotate(${r}) scale(${s})"><rect x="-82" y="-150" width="164" height="300" rx="30" fill="${C.ink}"/><rect x="-72" y="-140" width="144" height="280" rx="22" fill="url(#tel)"/><rect x="-22" y="-132" width="44" height="10" rx="5" fill="${C.ink}"/>${inner}</g>`;

scenes.rappel = svg(560, 480,
  papi({ x: 215, y: 215, s: 1.42, tilt: 6, eyes: 'joie' }) +
  phone(412, 316, 0.98, 8,
    `<circle cx="0" cy="-38" r="48" fill="#fff"/><path d="M-26-24C-18-32-20-44-18-52-14-72 14-72 18-52 20-44 18-32 26-24Z" fill="${C.sun}" stroke="${C.sun}" stroke-width="6" stroke-linejoin="round"/><circle cx="0" cy="-14" r="8" fill="${C.coral}"/>` +
    `<rect x="-54" y="28" width="108" height="34" rx="17" fill="${C.teal}"/><path d="M-10 45l8 8 14-15" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><rect x="-42" y="76" width="84" height="12" rx="6" fill="${C.mint}"/>`) +
  `<path d="M484 150q24 10 32 36M500 120q34 16 44 52" fill="none" stroke="${C.coral}" stroke-width="8" stroke-linecap="round"/>` +
  arm('M130 330C150 420 220 440 300 424', 'M300 424L338 412', [350, 408], '#F0A93A', S.deep, 54));

scenes.securite = svg(560, 480,
  papa({ x: 150, y: 236, s: 1.25, tilt: 6, eyes: 'joie', top: C.lilac }) +
  maman({ x: 420, y: 244, s: 1.22, tilt: -6 }) +
  phone(285, 312, 1.05, 0,
    heart(0, -26, 1.7, C.coral) +
    plus(0, -30, 25, '#fff') +
    [-36, -12, 12, 36].map((d) => `<circle cx="${d}" cy="66" r="8" fill="${C.teal}"/>`).join('')) +
  `<path d="M66 340C80 430 130 450 178 420" fill="none" stroke="#7563B3" stroke-width="48" stroke-linecap="round"/><circle cx="196" cy="404" r="19" fill="${S.deep.base}"/>` +
  `<path d="M504 344C492 430 442 450 392 420" fill="none" stroke="${C.tealD}" stroke-width="48" stroke-linecap="round"/><circle cx="374" cy="404" r="19" fill="${S.warm.base}"/>`);

const baobab = (x, y, s) => `<g transform="translate(${x} ${y}) scale(${s})"><path d="M-26 0C-20-60-30-110-54-150L-40-156C-26-130-14-118-8-116L-6-168H8L10-116C20-122 34-138 44-160L58-152C36-112 22-60 28 0Z" fill="${C.terreD}"/><ellipse cx="-56" cy="-168" rx="46" ry="26" fill="${C.leaf}"/><ellipse cx="2" cy="-192" rx="56" ry="32" fill="${C.leafD}"/><ellipse cx="58" cy="-168" rx="46" ry="26" fill="${C.leaf}"/></g>`;

scenes.centre = svg(600, 440,
  baobab(138, 416, 1.3) +
  `<rect x="150" y="190" width="340" height="230" rx="16" fill="#FFF3E2"/><rect x="150" y="340" width="340" height="80" fill="${C.terre}"/>` +
  `<path d="M128 200L320 92 512 200Z" fill="${C.coral}" stroke="${C.coral}" stroke-width="18" stroke-linejoin="round"/>` +
  `<circle cx="320" cy="158" r="34" fill="#fff"/>${plus(320, 158, 19, C.teal)}` +
  `<rect x="276" y="258" width="88" height="162" rx="14" fill="${C.teal}"/><rect x="286" y="268" width="68" height="152" rx="8" fill="#DFF5EF"/>` +
  [186, 396].map((x) => `<rect x="${x}" y="244" width="62" height="62" rx="12" fill="${C.sky}"/><path d="M${x + 31} 244V306M${x} 275H${x + 62}" stroke="#fff" stroke-width="6"/>`).join('') +
  `<clipPath id="porte"><rect x="200" y="200" width="260" height="214"/></clipPath><g clip-path="url(#porte)">` + soignante({ x: 320, y: 330, s: 0.5 }) + `</g>` +
  plant(520, 372, 0.95) + plant(228, 382, 0.7) +
  `<rect x="20" y="412" width="560" height="14" rx="7" fill="${C.leaf}"/>`);

scenes.repos = svg(560, 480,
  plant(466, 404, 1.15) +
  `<path d="M78 480V250C78 170 128 128 240 128S402 170 402 250V480Z" fill="${C.teal}"/>` +
  papi({ x: 240, y: 226, s: 1.3, tilt: -4 }) +
  `<rect x="44" y="330" width="84" height="170" rx="40" fill="${C.tealD}"/><rect x="352" y="330" width="84" height="170" rx="40" fill="${C.tealD}"/>` +
  arm('M142 338C140 400 160 420 196 420', 'M196 420L232 410', [240, 406], '#F0A93A', S.deep, 52) +
  arm('M340 338C344 400 326 420 296 420', 'M296 420L268 410', [264, 406], '#F0A93A', S.deep, 52) +
  `<path d="M222 362H282V396C282 414 270 422 252 422S222 414 222 396Z" fill="#fff"/><path d="M282 372c20 0 20 28 0 28" fill="none" stroke="#fff" stroke-width="7"/>${heart(252, 392, 0.34, C.coral)}` +
  `<path d="M240 350c-8-12 8-16 0-30M262 350c-8-12 8-16 0-30" fill="none" stroke="#ffffff" stroke-width="5" stroke-linecap="round" opacity=".9"/>`);

// --- Logo : un cœur à l'abri sous un toit. ---
const logo = (k = 1) => `<g transform="translate(256 256) scale(${k})"><path d="M-150-18L-22-134C-9-146 9-146 22-134L150-18C166-2 156 22 134 22H120V104C120 128 104 144 80 144H-80C-104 144-120 128-120 104V22H-134C-156 22-166-2-150-18Z" fill="#fff"/>${heart(0, 34, 2.05, C.coral)}${plus(0, 26, 27, '#fff')}</g>`;
scenes.logo = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">${logo(1.45)}</svg>`;
scenes.icone = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="1024" height="1024"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1F8F7C"/><stop offset="1" stop-color="#0A5548"/></linearGradient></defs><rect width="512" height="512" fill="url(#g)"/>${logo(1.06)}</svg>`;

for (const [name, content] of Object.entries(scenes)) writeFileSync(new URL(`./${name}.svg`, import.meta.url), content);
console.log(Object.keys(scenes).join(' '));

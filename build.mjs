import {cpSync, mkdirSync, readFileSync, statSync} from "node:fs";
const game=readFileSync("web/jeu/index.html","utf8");
const config=JSON.parse(game.match(/const GODOT_CONFIG = (.+);/)[1]);
for (const [file,size] of Object.entries(config.fileSizes)) {
  if (statSync("web/jeu/"+file).size!==size) throw new Error("Export incomplet pour "+file);
}
mkdirSync("dist",{recursive:true});
cpSync("web","dist",{recursive:true});
cpSync("godot/appuis.glb","dist/statue/appuis.glb");
cpSync("art/david","dist/atelier",{recursive:true});
import {writeFileSync} from "node:fs";
const additions=`<link rel="icon" href="/insigne.svg">
<style>
#status{background:#101b25}#status-splash{display:none}
#status:before{content:"David, l’Élu";font:clamp(34px,6vw,78px) Georgia,serif;color:#fff3d4;margin-bottom:16px}
#status-progress{position:relative;bottom:auto;accent-color:#ffd176;max-width:380px}
#rotation{display:none}
@media(orientation:portrait){#rotation{position:fixed;left:8%;right:8%;bottom:10vh;display:block;text-align:center;color:#fff3d4;font:16px/1.5 system-ui;pointer-events:none}}
</style>`;
writeFileSync("dist/jeu/index.html",game.replace('lang="en"','lang="fr"').replace("</head>",additions+"</head>").replace("</body>",'<div id="rotation">Tourne ton téléphone à l’horizontale pour jouer en grand.</div></body>'));
const gallery=readFileSync("dist/atelier/index.html","utf8");
writeFileSync("dist/atelier/index.html",gallery.replace("<body>",'<body><a href="/" style="display:block;margin-bottom:20px">← Retour au jeu</a>').replace("</head>",'<link rel="icon" href="/insigne.svg"></head>'));

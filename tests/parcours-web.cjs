// Exécuter avec Playwright et Chromium, après construction et mise en service de dist/.
// La console du jeu sert de témoin. Toutes les actions passent par le tactile.
const { chromium } = require("playwright")
const verifier = require("node:assert/strict")
const adresse = process.env.JEU || "http://127.0.0.1:4176/jeu/"

async function parcours(navigateur) {
  const page = await navigateur.newPage({
    viewport: {width: 844, height: 390}, hasTouch: true, isMobile: true
  })
  const tactile = await page.context().newCDPSession(page)
  let etat, image = 0
  const erreurs = []
  page.on("pageerror", e => erreurs.push(e.message))
  page.on("console", ligne => {
    if (ligne.type() === "error") erreurs.push(ligne.text())
    if (!ligne.text().startsWith("PARCOURS ")) return
    const [x,z,zone,page,actions,quetes,heure,transition,personne,choix] = JSON.parse(ligne.text().slice(9))
    etat = {x,z,zone,page,actions,quetes,heure,transition,personne,choix}
    image++
  })

  async function attendre(condition) {
    for (let i=0; i<1200; i++) {
      if (condition()) return
      await page.waitForTimeout(50)
    }
    throw Error("Délai dépassé pour " + condition + " en " + JSON.stringify(etat))
  }
  function point(x,y) {
    return {x:Math.round(422+(x-640)*390/720), y:Math.round(y*390/720)}
  }
  async function toucher(x,y) {
    const p = point(x,y), avant = image
    await page.touchscreen.tap(p.x,p.y)
    if (etat) await attendre(() => image > avant+1)
  }
  async function agir(cle) {
    const i = etat.actions.indexOf(cle)
    verifier(i >= 0, cle + " indisponible " + JSON.stringify(etat))
    console.log(cle, etat.x, etat.z)
    await toucher(1090,615-103*i)
  }
  async function porte(id) {
    const avant = etat.zone
    await agir("porte/"+id)
    await attendre(() => etat.zone !== avant && etat.transition <= 0)
  }
  async function parler(id) {
    await agir("parler/"+id)
    await attendre(() => etat.choix > 0 && etat.personne === id)
    await toucher(640,550)
    await attendre(() => etat.choix === 0)
    await toucher(640,620)
    await attendre(() => etat.page === "")
  }
  async function aller(axe, but) {
    const geste = (type,x,y) => tactile.send("Input.dispatchTouchEvent", {
      type, touchPoints:type === "touchEnd" ? [] : [{...point(x,y),id:17}]
    })
    for (let i=0; i<6; i++) {
      const distance = but-etat[axe], sens = Math.sign(distance)
      if (Math.abs(distance) < 0.68) return
      const pas = sens * (Math.abs(distance)<2 ? 40 : 76)
      await geste("touchStart",154,558)
      await geste("touchMove",154+(axe==="x"?pas:0),558+(axe==="z"?pas:0))
      await attendre(() => sens*(but-etat[axe]) < 0.58)
      await geste("touchEnd")
      const avant = image
      await attendre(() => image > avant+1)
    }
    throw Error("Destination non atteinte " + axe + " " + but)
  }
  async function ouvrir() {
    etat = null
    await page.goto(adresse+"?parcours=1")
    await page.locator("#status").waitFor({state:"detached",timeout:60000})
    await page.waitForTimeout(1800)
    await toucher(265,420)
    await attendre(() => etat)
    console.log("Ouverture",etat)
  }

  if (process.env.PORTRAIT) {
    await ouvrir()
    await porte("isai")
    await aller("z",7)
    await toucher(1180,60)
    await attendre(() => etat.page === "pause")
    await toucher(350,580)
    await attendre(() => etat.page === "portrait")
    await toucher(120,70)
    for (const [type,x] of [["touchStart",450],["touchMove",730],["touchEnd",730]]) {
      await tactile.send("Input.dispatchTouchEvent",{
        type,touchPoints:type==="touchEnd"?[]:[{...point(x,350),id:55}]
      })
    }
    await toucher(1130,70)
    await attendre(() => etat.page === "")
    await parler("isai")
    verifier.deepEqual(erreurs,[])
    console.log("Marche, portrait, rotation et dialogue validés")
    return
  }
  if (process.env.GUIDE) {
    await ouvrir()
    await toucher(880,60)
    await attendre(() => etat.page === "guide")
    await toucher(630,188)
    await toucher(320,600)
    await attendre(() => etat.page === "")
    await porte("isai")
    await toucher(1180,60)
    await toucher(932,450)
    await attendre(() => etat.heure >= 22)
    await toucher(880,60)
    await attendre(() => etat.page === "guide")
    await toucher(320,600)
    await attendre(() => etat.heure === 8 && etat.page === "guide")
    await toucher(320,600)
    await attendre(() => etat.page === "")
    const partie = await page.evaluate(() => JSON.parse(localStorage.getItem("david.bethleem.1")))
    verifier.equal(partie.suivi,1)
    verifier(partie.angle < 0)
    verifier.deepEqual(erreurs,[])
    console.log("Guide tactile, sortie, réveil et cap vers Noémi validés")
    return
  }
  if (process.env.ONCTION) {
    // Partie du lot précédent, après la victoire sur le lion, devant Isaï.
    await page.addInitScript(() => {
      if (!localStorage.getItem("david.bethleem.1")) {
        localStorage.setItem("david.bethleem.1", JSON.stringify({
          version:1,x:0,z:8,zone:"",heure:8,angle:0,suivi:0,
          quetes:{etapes:{troupeau:3,pain:0,eau:0},foi:2}
        }))
      }
    })
    await ouvrir()
    verifier.equal(etat.quetes.onction,1)
    await toucher(1010,58)
    await toucher(540,89)
    await toucher(990,518)
    await toucher(1032,87)
    await parler("isai")
    await aller("z",10.6)
    await porte("isai")
    await toucher(640,640)
    await aller("z",0)
    await agir("parler/samuel")
    await attendre(() => etat.choix > 0)
    await toucher(640,550)
    await attendre(() => etat.quetes.onction === 3 && etat.page === "dialogue")
    await toucher(640,620)
    await ouvrir()
    verifier.equal(etat.quetes.onction,3)
    const sauvegarde = await page.evaluate(() => JSON.parse(localStorage.getItem("david.bethleem.1")))
    verifier(sauvegarde.quetes.talents.includes("guide"))
    verifier.equal(sauvegarde.quetes.conversations.samuel.onction,0)
    verifier.deepEqual(erreurs,[])
    console.log("Migration, talent, onction et reprise validés")
    return
  }
  await ouvrir()
  await porte("isai")
  await aller("z",7)
  await parler("isai")
  await aller("x",7)
  await aller("z",1)
  await parler("voisine")
  await aller("x",8.6)
  await porte("voisine")
  await porte("voisine")
  await toucher(100,115)
  await aller("z",3.2)
  await aller("x",-7)
  await aller("z",1)
  await parler("potier")
  await aller("x",-8.6)
  await porte("atelier")
  await porte("atelier")
  await toucher(100,115)
  await aller("z",2.4)
  await aller("x",-3)
  await aller("z",-13)
  await parler("eliab")
  await aller("x",0)
  await aller("z",-15)
  await agir("troupeau")
  // La pierre en vol et le repli du lion masquent tous deux la commande.
  // Une pression peut arriver durant cette transition sur un appareil lent.
  for (let i=0; i<8 && etat.quetes.troupeau !== 3; i++) {
    await attendre(() => etat.actions.includes("fronde") || etat.quetes.troupeau === 3)
    if (etat.quetes.troupeau === 3) break
    const y = 615 - etat.actions.indexOf("fronde")*103
    const viser = (type, hauteur) => tactile.send("Input.dispatchTouchEvent", {
      type, touchPoints:type === "touchEnd" ? [] : [{...point(1090,hauteur),id:45}]
    })
    await viser("touchStart",y)
    await viser("touchMove",y-102)
    await viser("touchEnd")
    console.log("Lâcher de la fronde")
    const tir = image
    await attendre(() => image >= tir+2 || etat.quetes.troupeau === 3)
  }
  await attendre(() => etat.quetes.troupeau === 3)
  verifier.equal(etat.quetes.pain,3)
  await toucher(1180,60)
  await toucher(630,450)
  await attendre(() => etat.heure >= 18)
  const fin = etat
  await toucher(1180,60)
  await attendre(() => etat.page === "pause")
  await page.touchscreen.tap(420,318)
  await page.waitForTimeout(4500)
  await ouvrir()
  verifier(Math.hypot(etat.x-fin.x,etat.z-fin.z)<0.1)
  verifier.deepEqual(etat.quetes,fin.quetes)
  verifier(etat.heure >= 18)
  verifier.deepEqual(erreurs,[])
  console.log("Parcours tactile et reprise validés")
}

async function lancer() {
  const navigateur = await chromium.launch({
    executablePath:process.env.CHROMIUM || "/usr/bin/chromium",
    args:["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-dev-shm-usage"]
  })
  try { await parcours(navigateur) }
  finally { await navigateur.close() }
}
lancer().catch(e => { console.error(e); process.exitCode = 1 })

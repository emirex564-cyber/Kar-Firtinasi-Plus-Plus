#!/usr/bin/env node
const { execFileSync, spawn } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { version: localVersion } = require("../package.json");

const pkgRoot = path.join(__dirname, "..");
const sourcesDir = path.join(pkgRoot, "Sources");
const cacheDir = path.join(os.homedir(), "Library", "Caches", "kar-firtinasi-plus-plus");
const binary = path.join(cacheDir, "KarFirtinasiPlusPlus");

function getSources() {
  return fs
    .readdirSync(sourcesDir)
    .filter((f) => f.endsWith(".swift"))
    .sort()
    .map((f) => path.join(sourcesDir, f));
}

function fail(msg) {
  console.error(msg);
  process.exit(1);
}

function isStale() {
  if (!fs.existsSync(binary)) return true;
  const binMtime = fs.statSync(binary).mtimeMs;
  return getSources().some((f) => fs.statSync(f).mtimeMs > binMtime);
}

// Sürüm karşılaştırma işlevi eski betiklerle uyumluluk için korunmuştur.
function isNewerVersion(remote, local) {
  const next = remote.split(".").map(Number);
  const current = local.split(".").map(Number);
  if (next.some(Number.isNaN) || current.some(Number.isNaN)) return false;
  for (let i = 0; i < Math.max(next.length, current.length); i++) {
    const a = next[i] || 0;
    const b = current[i] || 0;
    if (a !== b) return a > b;
  }
  return false;
}

function build() {
  try {
    execFileSync("xcode-select", ["-p"], { stdio: "ignore" });
  } catch {
    fail(
      "Swift derleyicisi bulunamadı. Önce Xcode Command Line Tools'u kurun:\n\n  xcode-select --install\n"
    );
  }
  fs.mkdirSync(cacheDir, { recursive: true });
  const targetArch = os.arch() === "arm64" ? "arm64" : "x86_64";
  console.log("❄︎  Kar Fırtınası++ derleniyor (yalnızca ilk çalıştırmada gerekir)...");
  execFileSync("swiftc", ["-O", "-target", `${targetArch}-apple-macos13.0`, "-Xlinker", "-dead_strip", ...getSources(), "-o", binary], { stdio: "inherit" });
}

function start() {
  if (isStale()) build();
  const child = spawn(binary, [], { detached: true, stdio: "ignore" });
  child.unref();
  console.log("❄︎  Kar yağışı başladı. Menü çubuğunda ❄︎ simgesi görünecek.");
  console.log("   ❄︎ simgesine sol tıklayarak karı duraklatın/sürdürün; sağ tıklayarak menüyü açın.");
  console.log("   Kar; pencerelerin üstünde, Dock'ta ve ekranın alt kenarında birikir.");
  console.log("   Kar birikimi arttığında küçük kar temizleme aracı gelip alanı temizler.");
  console.log("   Durdurmak için: kar-firtinasi stop");
}

function makeApp() {
  try {
    execFileSync("xcode-select", ["-p"], { stdio: "ignore" });
  } catch {
    fail(
      "Swift derleyicisi bulunamadı. Önce Xcode Command Line Tools'u kurun:\n\n  xcode-select --install\n"
    );
  }
  execFileSync("zsh", [path.join(pkgRoot, "make-app.sh")], { stdio: "inherit" });
}

function stop() {
  try {
    execFileSync("pkill", ["-x", "KarFirtinasiPlusPlus"], { stdio: "ignore" });
    console.log("❄︎  Kar durdu; bahar geldi.");
  } catch {
    console.log("❄︎  Şu anda kar yağmıyor.");
  }
}

if (require.main === module) {
  if (process.platform !== "darwin") fail("Kar Fırtınası++ yalnızca macOS üzerinde çalışır.");

  const cmd = process.argv[2] || "start";
  if (cmd === "start") start();
  else if (cmd === "stop") stop();
  else if (cmd === "app") makeApp();
  else if (cmd === "rebuild") {
    if (fs.existsSync(binary)) fs.rmSync(binary);
    build();
    console.log("❄︎  Yeniden derlendi. Kar yağışını başlatmak için `kar-firtinasi` komutunu çalıştırın.");
  } else fail(`Bilinmeyen komut: ${cmd}\nKullanım: kar-firtinasi [start|stop|app|rebuild]`);
}

module.exports = { isNewerVersion };

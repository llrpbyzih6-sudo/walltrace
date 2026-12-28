// Run from the module root after moon build --target js --release
const fs = require('node:fs');
const kernel = fs.readFileSync('_build/js/release/build/bridge/bridge.js', 'utf8');
if (!kernel.includes("exports.probe =") || /<\/script/i.test(kernel)) throw new Error("Unexpected bundle format");
const html = fs.readFileSync('demo/page.html.in', 'utf8').replace('/*MOON*/', () => kernel);
fs.writeFileSync('_build/Walltrace.html', html);

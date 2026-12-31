// 在项目根目录运行。仅重新导出图标时需要 Node.js 和 ImageMagick 7。
// npm install --prefix build/brand --no-save @resvg/resvg-js@2.6.2
// node scripts/generate-icons.cjs
const fs = require('node:fs');
const { execFileSync } = require('node:child_process');
const { Resvg } = require('../build/brand/node_modules/@resvg/resvg-js');

const logo = fs.readFileSync('assets/brand/logo.svg', 'utf8');
const square = logo.replace('rx="30"', 'rx="0"');
const symbol = logo.replace('<g id="tile"', '<g display="none" id="tile"');
const markScale = (svg, scale) => svg.replace('scale(.48)', 'scale(' + scale + ')');
// Android 自适应图标的 108 dp 画布中心有直径 66 dp 的安全区。
const foreground = markScale(symbol, .30);
// Web 遮罩的安全区为画布中心直径 80% 的圆，阴影也随背景去掉。
const maskable = markScale(square.replace('<g id="clouds"', '<g display="none" id="clouds"'), .4);
const inset = (svg, margin) => svg.replace('viewBox="0 0 128 128"',
  `viewBox="-${margin} -${margin} ${128 + 2 * margin} ${128 + 2 * margin}"`);

function exportIcon(file, size, source = logo, opaque = false) {
  // 小图标加粗眼睛和嘴，去掉细碎的背景元素。
  if (size <= 48) {
    source = source.replace('<g id="clouds"', '<g display="none" id="clouds"')
      .replace('fill="#302944"', 'fill="#302944" stroke="#302944" stroke-width="3"')
      .replace('stroke-width="4"', 'stroke-width="8"');
  }
  const png = new Resvg(source, {fitTo: {mode: 'width', value: size}}).render().asPng();
  if (opaque) {
    execFileSync('magick', ['png:-', '-strip', '-alpha', 'off', 'PNG24:' + file], {input: png});
  } else {
    fs.writeFileSync(file, png);
  }
}

exportIcon('assets/brand/logo.png', 256);
exportIcon('assets/brand/mark.png', 256, markScale(symbol, .54));
exportIcon('web/favicon.png', 32);
for (const size of [192, 512]) {
  exportIcon(`web/icons/Icon-${size}.png`, size);
  exportIcon(`web/icons/Icon-maskable-${size}.png`, size, maskable, true);
}

for (const platform of ['ios', 'macos']) {
  const folder = `${platform}/Runner/Assets.xcassets/AppIcon.appiconset`;
  const catalog = JSON.parse(fs.readFileSync(folder + '/Contents.json', 'utf8'));
  for (const {filename, size, scale} of catalog.images) {
    const pixels = parseFloat(size) * parseFloat(scale);
    if (platform === 'ios') {
      exportIcon(folder + '/' + filename, pixels, square, true);
    } else {
      exportIcon(folder + '/' + filename, pixels, inset(logo, pixels <= 32 ? 8 : 15));
    }
  }
}

const res = 'android/app/src/main/res';
const densities = {mdpi:1, hdpi:1.5, xhdpi:2, xxhdpi:3, xxxhdpi:4};
for (const [density, factor] of Object.entries(densities)) {
  const dir = res + '/mipmap-' + density;
  exportIcon(dir + '/ic_launcher.png', 48 * factor, inset(logo, 4));
  exportIcon(dir + '/ic_launcher_foreground.png', 108 * factor, foreground);
}

// ICO 包含任务栏和资源管理器所用的多种分辨率。
const layers = [16, 20, 24, 32, 40, 48, 64, 128, 256].map(size => {
  const file = `build/brand/windows-${size}.png`;
  exportIcon(file, size);
  return file;
});
execFileSync('magick', [...layers, '-strip', 'windows/runner/resources/app_icon.ico']);

// Generates simple graybox meshes (OBJ, Z-up, cm, pivot at bottom centre) for the tycoon prototype.
// Usage: node gen_graybox_meshes.js <outDir>
const fs = require('fs'), path = require('path');
const out = process.argv[2] || '.';
function writeObj(name, mat, verts, uvs, faces) {
  let s = `# ${name}\no ${name}\n`;
  for (const v of verts) s += `v ${v[0].toFixed(3)} ${v[1].toFixed(3)} ${v[2].toFixed(3)}\n`;
  for (const t of uvs) s += `vt ${t[0].toFixed(4)} ${t[1].toFixed(4)}\n`;
  s += `usemtl ${mat}\n`;
  for (const f of faces) s += 'f ' + f.map(([v, t]) => `${v + 1}/${t + 1}`).join(' ') + '\n';
  fs.writeFileSync(path.join(out, name + '.obj'), s);
}
// Box 100x100x100, z 0..100
{
  const h = 50, V = [], T = [], F = [];
  const quad = (a, b, c, d) => { const i = V.length; V.push(a, b, c, d); const j = T.length; T.push([0,0],[1,0],[1,1],[0,1]); F.push([[i,j],[i+1,j+1],[i+2,j+2],[i+3,j+3]]); };
  quad([-h,-h,0],[-h,h,0],[h,h,0],[h,-h,0]);            // bottom (-Z)
  quad([-h,-h,100],[h,-h,100],[h,h,100],[-h,h,100]);    // top
  quad([h,-h,0],[h,h,0],[h,h,100],[h,-h,100]);          // +X
  quad([-h,h,0],[-h,-h,0],[-h,-h,100],[-h,h,100]);      // -X
  quad([h,h,0],[-h,h,0],[-h,h,100],[h,h,100]);          // +Y
  quad([-h,-h,0],[h,-h,0],[h,-h,100],[-h,-h,100]);      // -Y
  writeObj('SM_GB_Box', 'M_Body', V, T, F);
}
// Cylinder d=100, h=100, 32 sides
{
  const n = 32, r = 50, V = [], T = [], F = [];
  for (let i = 0; i <= n; i++) { const a = i / n * Math.PI * 2; V.push([Math.cos(a)*r, Math.sin(a)*r, 0], [Math.cos(a)*r, Math.sin(a)*r, 100]); T.push([i/n, 0], [i/n, 1]); }
  for (let i = 0; i < n; i++) { const a = i*2, b = (i+1)*2; F.push([[a,a],[b,b],[b+1,b+1],[a+1,a+1]]); }
  const cb = V.length, ct = cb + 1; V.push([0,0,0],[0,0,100]); T.push([0.5,0.5],[0.5,0.5]);
  for (let i = 0; i < n; i++) { const a = i*2, b = (i+1)*2; F.push([[cb,cb],[b,b],[a,a]]); F.push([[ct,ct],[a+1,a+1],[b+1,b+1]]); }
  writeObj('SM_GB_Cylinder', 'M_Body', V, T, F);
}
console.log('ok');

// One-shot generator for world 2/3 entries (rerun safe: strips ids>=25 first). Mult args: node tools/add_worlds.js [m2=3] [m3=9]
const fs=require('fs');const p=__dirname+'/../data/brainrots.json';
const m2=parseFloat(process.argv[2]||3),m3=parseFloat(process.argv[3]||9);
let b=JSON.parse(fs.readFileSync(p,'utf8')).filter(x=>x.id<25);
const base=k=>b.find(x=>x.key===k);
const W=[
 [2,m2,[['W2R01','Cocconutto Sabbiolino',1,'R03'],['W2R02','Pinguino Surfarello',1,'R06'],
  ['W2E01','Granchio Maracasso',2,'E02'],['W2E02','Tropicalo Bumbalo',2,'E05'],
  ['W2L01','Delfinetto Cocktailo',3,'L01'],['W2L02','Squalo Ombrellone',3,'L04'],
  ['W2M01','Polpo Tikitaka',4,'M01'],['W2M02','Kakatua Lavalampo',4,'M02']]],
 [3,m3,[['W3R01','Pupazzo Nevicozzo',1,'R03'],['W3R02','Gelatino Brrrino',1,'R06'],
  ['W3E01','Orsetto Igloolo',2,'E02'],['W3E02','Slittino Ghiacciolo',2,'E05'],
  ['W3L01','Yeti Spaghettino',3,'L01'],['W3L02','Pinguinetto Turbino',3,'L04'],
  ['W3M01','Mammuto Cioccolatto',4,'M01'],['W3M02','Aurora Bumbolina',4,'M02']]]];
let id=25;
for(const [w,m,list] of W)for(const [key,name,rar,ref] of list){const r=base(ref);
 b.push({id:id++,key,name,rarity:rar,price:r.price*m,income:r.income*m,weight:r.weight,world:w});}
fs.writeFileSync(p,JSON.stringify(b,null,2)+'\n');

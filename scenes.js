// [label, minimum, maximum, step, initial value, suffix]
const speed = ['Скорость', .05, 2, .05, 1, '×'];
const glow = ['Свечение', .2, 2.2, .01, 1.15, ''];
const angle = ['Наклон диска', -45, 45, 1, 13, '°'];
export const scenes = [
  { id:'hole', title:'Чёрная дыра', palette:0, space:true,
    params:[speed,['Масса',.45,1.65,.01,1,''],glow,angle] },
  { id:'galaxy', title:'Галактика', palette:1, space:true,
    params:[speed,['Рукава',2,7,1,3,''],glow,['Закручивание',2,9,.1,5.2,'']] },
  { id:'ocean', title:'Океан', palette:1,
    params:[speed,['Высота волн',.15,2,.01,1,''],['Ветер',.2,2,.01,.92,''],['Высота солнца',1,24,1,7,'°']] },
  { id:'glass', title:'Жидкое стекло', palette:0,
    params:[speed,['Преломление',1.05,2.5,.01,1.48,''],['Дисперсия',0,1,.01,.5,''],['Деформация',0,1,.01,.56,'']] },
  { id:'fractal', title:'Фрактал', palette:2,
    params:[speed,['Степень',3,12,1,8,''],['Рельеф',.2,1.8,.01,1,''],['Свет',.35,2,.01,1.18,'']] },
  { id:'fire', title:'Огонь и дым', palette:2,
    params:[speed,['Высота пламени',.4,1.65,.01,1,''],['Жар',.4,1.6,.01,1,''],['Плотность дыма',0,2,.01,.84,'']] },
  { id:'ink', title:'Чернила', palette:3,
    params:[speed,['Сила потока',.1,2,.01,1,''],['Размер кисти',.02,.18,.01,.07,''],['Затухание',.1,2,.01,.7,'']] },
  { id:'particles', title:'Частицы', palette:4,
    params:[speed,['Количество',.1,4,.1,2,' млн'],['Размер',.5,3,.05,1,''],['Сила реакции',.1,2,.01,1,'']] },
];

export const palettes = [
  ['Сверхновая','#5230dc','#ae79ff','#ffcca4'],
  ['Лёд','#183dc3','#2aafff','#83fffa'],
  ['Пламя','#c42a25','#ff7f28','#ffe17d'],
  ['Мята','#087376','#27d4a9','#b4ffbe'],
  ['Неон','#7221d1','#f34bb4','#fbb7d3'],
  ['Серебро','#565967','#b3b5c3','#fff']
];

export const defaults = scene => ({
  params: scene.params.map(p => p[4]), palette:scene.palette,
  camera:[0,0], zoom:1, time:0
});

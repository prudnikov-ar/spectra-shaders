# Spectra

20 интерактивных сцен на **WebGL 2 и GLSL**. Соберите пучок света в фокус, направьте луч в призму или нарисуйте завихрения в чернилах.

**[Открыть в браузере](https://prudnikov-ar.github.io/spectra-shaders/)** · **[Скачать Spectra в ZIP](https://github.com/prudnikov-ar/spectra-shaders/archive/refs/heads/main.zip)** · [Галерея](#галерея) · [Запуск из исходников](#разработка)

Распакуйте архив, откройте папку `spectra-shaders-main` и дважды щёлкните **`Spectra.html`**. Нужен только браузер с WebGL 2. Этот файл можно перенести отдельно и запускать без интернета и Node.js.

[![Сцена «Линзы» в Spectra. Пять белых лучей сходятся между линзами и расходятся цветным веером](docs/spectra.png)](https://prudnikov-ar.github.io/spectra-shaders/?scene=lenses)

## На телефоне

Откройте [«Жидкое стекло»](https://prudnikov-ar.github.io/spectra-shaders/?scene=glass). Вращайте фигуру одним пальцем, меняйте масштаб двумя. Чтобы настроить блики как на втором скриншоте, нажмите кнопку с ползунками в правом верхнем углу, выберите палитру «Лёд» и увеличьте дисперсию до 0,85.

<p align="center">
  <a href="docs/glass-mobile.png"><img src="docs/glass-mobile.png" width="38%" alt="Жидкое стекло на телефоне с лентой сцен и кнопками управления"></a>
  &nbsp;
  <a href="docs/glass-mobile-settings.png"><img src="docs/glass-mobile-settings.png" width="38%" alt="Панель параметров Жидкого стекла с выбранной палитрой «Лёд» и дисперсией 0,85"></a>
</p>

## Галерея

Нажмите на название сцены, чтобы запустить её в браузере, или на картинку, чтобы открыть код шейдера. В самой Spectra выбирайте сцену по номеру или по миниатюре. Ленту можно прокручивать колёсиком мыши, пальцем или кнопками по краям.

| [1 · Чёрная дыра](https://prudnikov-ar.github.io/spectra-shaders/?scene=hole) | [2 · Галактика](https://prudnikov-ar.github.io/spectra-shaders/?scene=galaxy) |
| :--- | :--- |
| [![Светящийся аккреционный диск](assets/hole.webp)](shaders/hole.glsl) | [![Спиральные рукава галактики](assets/galaxy.webp)](shaders/galaxy.glsl) |
| Потяните вверх, чтобы заглянуть за край диска. | Измените число рукавов и закручивание спирали. |
| **[3 · Океан](https://prudnikov-ar.github.io/spectra-shaders/?scene=ocean)** | **[4 · Жидкое стекло](https://prudnikov-ar.github.io/spectra-shaders/?scene=glass)** |
| [![Солнечная дорожка на волнах](assets/ocean.webp)](shaders/ocean.glsl) | [![Преломление света в стекле](assets/glass.webp)](shaders/glass.glsl) |
| Опустите солнце к горизонту и поднимите волны. | Увеличьте дисперсию, чтобы разделить цвета в бликах. |
| **[5 · Фрактал](https://prudnikov-ar.github.io/spectra-shaders/?scene=fractal)** | **[6 · Огонь и дым](https://prudnikov-ar.github.io/spectra-shaders/?scene=fire)** |
| [![Трёхмерный фрактал Mandelbulb](assets/fractal.webp)](shaders/fractal.glsl) | [![Объёмное пламя с искрами](assets/fire.webp)](shaders/fire.glsl) |
| Приблизьте Mandelbulb и измените его степень. | Замедлите пламя и увеличьте плотность дыма. |
| **[7 · Чернила](https://prudnikov-ar.github.io/spectra-shaders/?scene=ink)** | **[8 · Частицы](https://prudnikov-ar.github.io/spectra-shaders/?scene=particles)** |
| [![Бирюзовые потоки красителя](assets/ink.webp)](shaders/fluid.glsl) | [![Ленты из миллионов светящихся частиц](assets/particles.webp)](shaders/points.glsl) |
| Зажмите кнопку мыши и нарисуйте завихрение. | Курсор отталкивает точки, нажатие притягивает. Попробуйте до 4 млн частиц. |
| **[9 · Северное сияние](https://prudnikov-ar.github.io/spectra-shaders/?scene=aurora)** | **[10 · Плазменный шар](https://prudnikov-ar.github.io/spectra-shaders/?scene=plasma)** |
| [![Зелёное сияние над горным озером](assets/aurora.webp)](shaders/aurora.glsl) | [![Электрические разряды внутри стеклянного шара](assets/plasma.webp)](shaders/plasma.glsl) |
| Поднимите горизонт и усильте ветер, чтобы увидеть рябь на озере. | Наведите курсор на шар и нажмите, чтобы усилить разряд. |
| **[11 · Медуза](https://prudnikov-ar.github.io/spectra-shaders/?scene=jelly)** | **[12 · Луч и зеркала](https://prudnikov-ar.github.io/spectra-shaders/?scene=optics)** |
| [![Светящаяся медуза под водой](assets/jelly.webp)](shaders/jelly.glsl) | [![Три зеркала направляют белый луч в призму](assets/optics.webp)](shaders/optics.glsl) |
| Подсветите медузу курсором и измените длину щупалец. | Потяните зеркало или призму, чтобы повернуть их. Тяните за фон, чтобы менять угол луча. |
| **[13 · Дождь на стекле](https://prudnikov-ar.github.io/spectra-shaders/?scene=rain)** | **[14 · Пруд с кои](https://prudnikov-ar.github.io/spectra-shaders/?scene=caustics)** |
| [![Капли дождя на стекле](assets/rain.webp)](shaders/rain.glsl) | [![Три карпа кои и солнечные блики на каменном дне](assets/caustics.webp)](shaders/caustics.glsl) |
| Проведите пальцем или мышью с зажатой кнопкой, чтобы протереть стекло. | Коснитесь воды в двух местах и проследите, как волны меняют блики на дне и чешуе рыб. |
| **[15 · Мягкие тени](https://prudnikov-ar.github.io/spectra-shaders/?scene=shadows)** | **[16 · Призма](https://prudnikov-ar.github.io/spectra-shaders/?scene=prism)** |
| [![Шар и золотые кольца в солнечном дворе с арками](assets/shadows.webp)](shaders/shadows.glsl) | [![Призма разлагает белый луч в спектр](assets/prism.webp)](shaders/prism.glsl) |
| Двигайте солнце курсором. Зажмите кнопку мыши и потяните, чтобы сменить ракурс. | Направьте луч на грань призмы и увеличьте дисперсию, чтобы расширить спектр. |
| **[17 · Мягкие тени 2D](https://prudnikov-ar.github.io/spectra-shaders/?scene=shadows2d)** | **[18 · Линзы](https://prudnikov-ar.github.io/spectra-shaders/?scene=lenses)** |
| [![Свет от лампы и тени плоских фигур](assets/shadows2d.webp)](shaders/shadows2d.glsl) | [![Пять лучей сходятся в фокусе между двумя линзами](assets/lenses.webp)](shaders/lenses.glsl) |
| Перемещайте лампу курсором или пальцем. Нажмите, чтобы сделать свет ярче. | Перетащите любую линзу. Потяните за фон, чтобы изменить высоту и угол пучка. |
| **[19 · Неоновый тоннель](https://prudnikov-ar.github.io/spectra-shaders/?scene=tunnel)** | **[20 · Калейдоскоп](https://prudnikov-ar.github.io/spectra-shaders/?scene=kaleido)** |
| [![Светящиеся грани тоннеля](assets/tunnel.webp)](shaders/tunnel.glsl) | [![Симметричный узор из лепестков](assets/kaleido.webp)](shaders/kaleido.glsl) |
| Тяните в сторону, чтобы сменить направление полёта. Попробуйте изменить число граней. | Поверните узор и добавьте лепестков. |

### Два опыта со светом

**Линзы** (`Shift+8`). Начните с пяти лучей. Сдвиньте вторую линзу к точке их пересечения, затем плавно переведите «Кривизну второй» от −1 до +1. Линза из вогнутой станет выпуклой. Чтобы увидеть, как меняется траектория одного луча, выставьте «Лучи» на 1 и потяните фон вверх.

**Луч и зеркала** (`Shift+2`). Нажмите `R`, затем медленно тяните призму вправо. При некоторых углах свет сначала отражается внутри стекла и только потом выходит наружу. Нажмите `Пробел`, чтобы рассмотреть путь луча. На паузе оптику можно двигать.

Для каждого луча Spectra рассчитывает отражение и преломление отдельно для 23 участков спектра в [линзах](lenses.js) и 15 в [призме с зеркалами](optics.js). Дисперсия усилена, чтобы цвета были видны даже на небольшом экране.

<details>
<summary>Источники идей для шейдеров</summary>

Шейдеры написаны на GLSL специально для Spectra.

- Северное сияние — [Lawlor и Genetti, Interactive Volume Rendering Aurora on the GPU](https://www.cs.uaf.edu/~olawlor/papers/2010/aurora/lawlor_aurora_2010.pdf).
- Плазменный шар — [lumenfruit, 2D Lightning](https://godotshaders.com/shader/2d-lightning-electric-arc-plasma/) и [Akshay Pachouri, Argon Orchid](https://www.akshaypachouri.com/shaders/globe-tendril-arcs/).
- Медуза — [Cyanilux, Jellyfish Shader Breakdown](https://www.cyanilux.com/tutorials/jellyfish-shader-breakdown/).
- Неоновый тоннель — [Lode Vandevenne, Tunnel Effect](https://lodev.org/cgtutor/tunnel.html).
- Дождь на стекле — [Lucas Bebber, Rain & Water Effect Experiments](https://tympanus.net/codrops/2015/11/04/rain-water-effect-experiments/).
- Калейдоскоп — [Daniel Ilett, Crazy Kaleidoscopes](https://danielilett.com/2020-02-19-tut3-8-crazy-kaleidoscopes/).
- Мягкие тени — [João Costa, Ray Marching](https://www.joaocosta.eu/Talks/RayMarching/).
- Призма — [PhET, Bending Light](https://phet.colorado.edu/en/simulation/bending-light).
- Мягкие тени 2D — [Ryan Kaplan, Ray Marching Soft Shadows in 2D](https://www.rykap.com/2020/09/23/distance-fields/).

</details>

## Управление

Подсказка под названием сцены объясняет, как управлять эффектом мышью или пальцем. Меняйте масштаб колёсиком или двумя пальцами. На телефоне параметры открываются кнопкой с ползунками.

| Клавиша | Действие | Клавиша | Действие |
| --- | --- | --- | --- |
| `1`–`9`, `0` | Сцены 1–10 | `Shift+1`–`Shift+9`, `Shift+0` | Сцены 11–20 |
| `←` `→` | Предыдущая и следующая сцены | `Пробел` | Пауза / продолжить |
| `P` | Панель параметров | `R` | Сброс сцены |
| `H` | Скрыть интерфейс | `F` | На весь экран |
| `S` | Сохранить PNG | `/` | Справка |

Режим **Авто** подстраивает разрешение под FPS. Если «Частицы» подтормаживают, уменьшите параметр «Количество».

## Разработка

Понадобятся Git и Node.js. Проверено с Node.js 22. У проекта нет зависимостей.

```sh
git clone https://github.com/prudnikov-ar/spectra-shaders.git
cd spectra-shaders
npm start
```

Откройте [127.0.0.1:5173](http://127.0.0.1:5173). Чтобы остановить сервер, нажмите `Ctrl+C` в терминале. Если порт занят, его можно изменить через переменную окружения `PORT`.

Меняйте [шейдеры](shaders/) и [параметры сцен](scenes.js), затем обновляйте страницу. Команда `npm run standalone` заново собирает автономный `Spectra.html` из исходников.

[Шрифт Onest · SIL Open Font License 1.1](assets/Onest-OFL.txt)

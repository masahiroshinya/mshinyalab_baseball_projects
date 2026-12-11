# COP（圧力中心）を学ぶ

作成：2026-12-10　加藤 和太郎（student）、Claude Code

床反力のフィルタを勉強したとき（`Experiments/Preliminary experiments/2026-05-13/MATLAB/s4_SingleTrialAnalysisScratch/s401_filter_mocap_data/`）と同じく、デモのスクリプトを動かしながら順に学ぶ。

---

## 何のために学ぶか（本題）

[判断戦略と動作の変容](../判断戦略と動作の変容.md)の問い：**Go/Stop では HT が長い。そのあいだに体重はどう動いているのか（体重移動が多いのか）。**

- 両足の Fz の割合（踏み込み足 ÷ 両足）では、踏み込み足が着くまでずっと 0 なので、HT のあいだの体重の動きが見えない
- COP を使うと、後ろ足 1 枚の上での体重の動き（かかと寄り・つま先寄り）も見える
- 軌跡（top マーカー）の分析と並行して進める。各ステップの終わりの「本題とのつながり」で、問いに戻る

---

## 学習の流れ

| ステップ | 内容                                     | スクリプト                  | 図（こう出れば正しい）                         |
| -------- | ---------------------------------------- | --------------------------- | ---------------------------------------------- |
| 1        | COP とは何か                             | `cop_step1_concept.m`     | [step1](figure/step1_COPは力の重み付き平均.png) |
| 2        | フォースプレートは COP をどう計算するか  | `cop_step2_from_moment.m` | [step2](figure/step2_モーメントからCOP.png)     |
| 3        | 2 枚のプレートを合わせた「全体の COP」   | `cop_step3_one_trial.m`   | [step3](figure/step3_全体のCOP_S06.png)         |
| 4        | COP を読むときの注意（重心との違いなど） | （読み物）                  |                                                |
| 5        | 本題で使う指標を決める                   | （相談しながら）            |                                                |

**進め方**

1. 各ステップのスクリプト（このファイルの最後の「コード」）を、`COP勉強/code/` に自分で保存する（student ロールのため、AI はコードを置かない）
2. MATLAB の現在のフォルダを `COP勉強/code/` にして実行し、図が `COP勉強/figure/` の図と同じになるか確かめる
3. 各ステップの「確かめること」を見て、分かったこと・疑問を `stepN_学習ログ.md` に書く（フィルタの勉強と同じ）

---

## Step 1：COP とは何か

### 定義

立っているとき、足の裏は 1 点ではなく、**面全体で床を押している**。押す強さは場所によって違う。たとえば、かかとに体重をのせればかかとを強く押し、つま先立ちになればつま先を強く押す。

この足の裏全体の力を、**1 本の力にまとめて考える**。そのまとめた 1 本の力がかかっている点が **COP（Center of Pressure、圧力中心）** で、床反力の作用点ともいう。COP は床の上の点で、位置は前後（x）と左右（y）の 2 つの座標で表す（単位は mm）。

ひとことで言えば、**COP は「足の裏のどこに体重がのっているか」を 1 点で表したもの**。かかとに体重をのせれば COP はかかとの近くに、つま先に体重をのせれば COP はつま先の近くに来る。

### 計算のしかた

例として、足の裏を 3 点（かかと・母趾球・つま先）で床を押すものとする。ここでは**前後の位置（x）だけ**を考える。かかとの位置を 0 mm として、つま先の向きに位置を測る。

| 点     | 位置   | 押す力 |
| ------ | ------ | ------ |
| かかと | 0 mm   | 500 N  |
| 母趾球 | 180 mm | 150 N  |
| つま先 | 240 mm | 50 N   |

COP は、**各点の「力 × 位置」を足し合わせて、力の合計で割る**と求まる。

$$
\mathrm{COP} = \frac{500 \times 0 + 150 \times 180 + 50 \times 240}{500 + 150 + 50} = \frac{39000}{700} \approx 56\ \mathrm{mm}
$$

単位は、分子が「力 × 位置」で N·mm、分母が力で N なので、N·mm ÷ N = **mm**（N が約分されて、位置の単位だけが残る）。COP は「位置」なので、単位が mm になるのは当然とも言える。

かかと（0 mm）を強く押しているので、COP はかかとに近い 56 mm になる。3 点のまんなか（140 mm）にはならない。

これは**平均の一種**と考えるとわかりやすい。ふつうの平均（0、180、240 の平均 = 140 mm）は、どの点も同じ扱いで計算する。COP は、**強く押している点ほど大きく数える平均**なので、強く押している点の近くに来る。

点がいくつあっても同じで、点 i の鉛直の力を F<sub>z,i</sub>、前後の位置を x<sub>i</sub>、左右の位置を y<sub>i</sub> とすると

$$
\mathrm{COP}_x = \frac{\sum_i F_{z,i}\, x_i}{\sum_i F_{z,i}}
\qquad \left( = \frac{\text{各点の（力 × 前後の位置）の合計}}{\text{力の合計}} \right)
$$

$$
\mathrm{COP}_y = \frac{\sum_i F_{z,i}\, y_i}{\sum_i F_{z,i}}
\qquad \left( = \frac{\text{各点の（力 × 左右の位置）の合計}}{\text{力の合計}} \right)
$$

- 2 つの式のちがいは、分子の位置が x か y かだけ。分母（力の合計）は同じ
- どちらも、かける力は**鉛直の力 F<sub>z</sub>**（床を真下に押す力）。前後・左右の力（F<sub>x</sub>・F<sub>y</sub>）は使わない
- COP<sub>x</sub> と COP<sub>y</sub> の 2 つで、床の上の 1 点（COP<sub>x</sub>, COP<sub>y</sub>）が決まる

### デモ（`cop_step1_concept.m`）

上の計算の例と同じ 3 点で、力の配分を 3 通りに変える（合計はどれも 700 N）。いちばん上の「かかと寄り」が、上で計算した例。

![Step 1](figure/step1_COPは力の重み付き平均.png)

### 確かめること

1. 合計の力は同じなのに、配分が変わると COP が動く（かかと寄り 56 mm → つま先寄り 184 mm）
2. COP は強く押している点の近くに来る（強く押している点ほど大きく数える平均だから）
3. COP は足の裏の範囲の外には出ない（両足なら、両足を囲む範囲の外には出ない）

### 重心（COM）とは別のもの

- 重心（COM、Center of Mass）：体の質量の中心。**体の中**の点（3 次元）
- COP：力の作用点。**床の上**の点（2 次元）
- 静かに立っているときは、COP は重心の真下のあたりを行ったり来たりする。動いているときは、COP と重心の真下はずれる（Step 4）

### 本題とのつながり

合計の力（Fz）が変わらなくても、足の裏の中で体重を動かせば COP は動く。**HT のあいだ（後ろ足だけで立っている）も、後ろ足の COP を見れば、体重がかかと寄りかつま先寄りか（捕手側か投手側か）が分かる**。Fz の割合では見えなかったところ。

---

## Step 2：フォースプレートは COP をどう計算するか

### プレートが測っているもの

フォースプレートは、足の裏の圧力の分布を直接は測れない。測っているのは次の 6 つ。

- 力の合計：Fx・Fy・Fz [N]
- プレートの中心まわりのモーメント：Mx・My・Mz [N·m]

### モーメントとは

**モーメント**は、力が物を**回そうとする働き**の大きさ。ドアを押すとき、ちょうつがいの近くを押すより、ドアノブ（ちょうつがいから遠いところ）を押すほうが軽く回る。同じ力でも、**回る中心（軸）から遠いところにかかるほど、回す働きは大きい**。

$$
\text{モーメント} = \text{力} \times \text{軸からの距離}
$$

単位は N × m で **N·m**。

### いちばん簡単な場合：真下に押す力だけ

フォースプレートの中心を原点にして、前後を x、左右を y、上下を z とする。まず、**真下に押す力（Fz）だけ**がかかり、横向きの力はないとする。

COP がプレートの中心から前に x = 0.1 m ずれたところにあり、Fz = 700 N で押しているとする。このとき、プレートは中心のまわりで（左右の向きの軸、y 軸のまわりで）前に傾けられようとする。その大きさは

$$
M_y = 700\ \mathrm{N} \times 0.1\ \mathrm{m} = 70\ \mathrm{N \cdot m}
$$

プレートは、この**モーメントと力の両方**を測っている。だから逆に、

$$
\text{距離} = \frac{\text{モーメント}}{\text{力}} = \frac{70\ \mathrm{N \cdot m}}{700\ \mathrm{N}} = 0.1\ \mathrm{m}
$$

と、**COP が中心からどれだけずれているか**が分かる。これがフォースプレートが COP を求める考え方。「てこの長さ ＝ モーメント ÷ 力」とも言える。

左右のずれ（y）も同じで、こちらは前後の向きの軸（x 軸）のまわりのモーメント M<sub>x</sub> から求まる。

- 前後のずれ（x）→ y 軸のまわりのモーメント（M<sub>y</sub>）から
- 左右のずれ（y）→ x 軸のまわりのモーメント（M<sub>x</sub>）から

軸の名前と、ずれの向きが入れかわるのは、**軸に直角な向きのずれ**が回す働きになるから（シーソーの軸が左右に通っていれば、前後にずれた力がシーソーを傾ける）。

### 正確な式（向きの符号と、横向きの力も入れる）

上の計算は大きさだけを見た。実際は、回る向き（符号）と、横向きの力（Fx・Fy）も入れて計算する。そのために使うのが**外積**（×）。点 r = (x, y, z) に力 F = (F<sub>x</sub>, F<sub>y</sub>, F<sub>z</sub>) がかかると、原点まわりのモーメントは M = r × F で、成分で書くと

$$
M_x = y F_z - z F_y, \qquad M_y = z F_x - x F_z, \qquad M_z = x F_y - y F_x
$$

各項の意味：

| 式 | 前の項 | 後ろの項 |
| --- | --- | --- |
| M<sub>x</sub> = y F<sub>z</sub> − z F<sub>y</sub> | 左右に y ずれた点を真下に押す → x 軸のまわりに回す（上の「簡単な場合」と同じ） | 高さ z の点を左右に押す → これも x 軸のまわりに回す |
| M<sub>y</sub> = z F<sub>x</sub> − x F<sub>z</sub> | 高さ z の点を前後に押す → y 軸のまわりに回す | 前後に x ずれた点を真下に押す → y 軸のまわりに回す（上の「簡単な場合」と同じ） |

- 符号（＋・−）は回る向きを表す。外積の計算から自然に決まるので、覚えなくてよい
- M<sub>z</sub>（上下の軸のまわりのモーメント、足をねじる働き）は COP の計算には使わない

#### 補足：外積と内積（かんたんに）

位置 r や力 F のように、**向きと大きさをもつ量**をベクトルという。2 つのベクトルの「かけ算」には、**内積**と**外積**の 2 種類がある。

| | 内積 a・b | 外積 a × b |
| --- | --- | --- |
| 答え | **数**（向きをもたない） | **ベクトル**（向きをもつ） |
| 大きさ | \|a\|\|b\| cos θ | \|a\|\|b\| sin θ |
| 意味 | a と b が**どれだけ同じ向きか** | a と b が**どれだけ直角か**（2 つが作る平行四辺形の面積） |
| 0 になるとき | a と b が直角 | a と b が平行（同じ向き・逆向き） |
| 向き | なし | a と b の両方に直角（右ねじの向き） |
| 力学の例 | 仕事 ＝ 力・動いた距離 | モーメント ＝ r × F |

θ は a と b のなす角。

**内積の例（仕事）**：荷物を前に押して前に動かせば、力は全部仕事になる（cos 0° = 1）。真上に持ち上げる力で荷物を横に運んでも、その力は仕事をしない（cos 90° = 0）。成分では a・b = a<sub>x</sub>b<sub>x</sub> + a<sub>y</sub>b<sub>y</sub> + a<sub>z</sub>b<sub>z</sub>。COP の計算には使わない。

**外積とモーメント**：M = r × F の大きさは |r||F| sin θ。ここで **|r| sin θ は、O から「力の線」（力の向きに伸ばした線）までの最短距離**、つまり腕の長さになる。なので

$$
|M| = |F| \times |r| \sin\theta = \text{力} \times \text{腕の長さ}
$$

で、上の「モーメント ＝ 力 × 軸からの距離」と同じことを言っている。

- 力の線が O を通る（r と F が平行、sin θ = 0）と、モーメントは 0。ちょうつがいに向かってドアを押しても回らないのと同じ
- 外積の答えの向き（M の向き）は**回転の軸の向き**。どちら回りかは右ねじで決まる（右ねじを回したとき、ねじが進む向きが M の向き）。式の ＋・− はここから出てくる

**外積の成分の計算**：a = (a<sub>x</sub>, a<sub>y</sub>, a<sub>z</sub>)、b = (b<sub>x</sub>, b<sub>y</sub>, b<sub>z</sub>) のとき

$$
\mathbf{a} \times \mathbf{b} = (a_y b_z - a_z b_y,\ \ a_z b_x - a_x b_z,\ \ a_x b_y - a_y b_x)
$$

x 成分は y と z、y 成分は z と x、z 成分は x と y の組み合わせ（x → y → z → x と順にまわる）。a を r = (x, y, z)、b を F = (F<sub>x</sub>, F<sub>y</sub>, F<sub>z</sub>) にすると、上の M<sub>x</sub>・M<sub>y</sub>・M<sub>z</sub> の式になる。

**横向きの力が入る理由**：プレートの中のモーメントを測る原点は、表面よりわずかに下にある（このデータでは 3 mm）。足は表面を押すので、力のかかる点の高さは z = z₀（原点から表面までの高さ）になる。高さがあると、前後・左右に押す力（F<sub>x</sub>・F<sub>y</sub>）もプレートを回す働きをする。

z = z₀ を入れて、x と y について解く（M<sub>y</sub> の式を x について、M<sub>x</sub> の式を y について解くだけ）と

$$
x = \frac{z_0 F_x - M_y}{F_z}, \qquad y = \frac{M_x + z_0 F_y}{F_z}
$$

横向きの力がなく（F<sub>x</sub> = F<sub>y</sub> = 0）、z₀ = 0 なら、x = −M<sub>y</sub> / F<sub>z</sub>、y = M<sub>x</sub> / F<sub>z</sub> になり、上の「距離 ＝ モーメント ÷ 力」と同じ形になる。上の例を符号つきで計算すると、M<sub>y</sub> = −x F<sub>z</sub> = −0.1 × 700 = −70 N·m なので、x = −(−70) / 700 = 0.1 m（前に 0.1 m）と、同じ答えになる。

これがプレートの中心からのずれ [m]。中心の位置（`ForcePlateLocation` の 4 隅の平均）に足すと、実験室の座標の COP になる。

- z₀：このデータでは、Qualisys の COP と合うように求めると 0.003 m（モーメントの原点から表面まで 3 mm）。0 にしても差は 2 mm くらいまで
- Fz で割るので、**Fz が 0 に近いと（足が乗っていないと）COP はとび回る**。Qualisys は、Fz がとても小さいときはプレートの中心の値を出している

### デモ（`cop_step2_from_moment.m`）

Qualisys の書き出しファイル（`04_Data/S06/S06_simple0003.mat`）には、Qualisys が計算した COP も入っている。自分で計算した COP と比べる。

![Step 2](figure/step2_モーメントからCOP.png)

### 確かめること

1. 自分で計算した COP（赤）が、Qualisys の COP（黒）と重なる（差 0.00 mm と表示される）
2. 踏み込み足が浮いているとき（右上の 1.7〜3.6 s）、Qualisys の COP は 905 mm（プレート 2 の中心）に張りついている
3. `z0` を 0 にして実行し直すと、差が 2 mm くらいまで増える

### 本題とのつながり

x3（`DataArray`）には COP は残っていないが、**`Moment1`・`Moment2`・`FPLocation1`・`FPLocation2` が残っているので、全試行で COP を計算できる**。

注意：x3 の力は、`load_qualisys_mat.m` で**符号を反転してある**（体が受ける向きにするため、`-Data.Force(1).Force'`）。モーメントは反転していない。なので x3 で計算するときは、上の式の F を −F に置きかえる（Step 3 の `plateCOP`）。

---

## Step 3：2 枚のプレートを合わせた「全体の COP」

### 考え方

2 枚のプレートの COP を、それぞれの Fz で重み付けして平均する（Step 1 と同じ考え方を、足 2 本に広げたもの）。

$$
\mathrm{COP}_{全体} = \frac{F_{z1}\, \mathrm{COP}_1 + F_{z2}\, \mathrm{COP}_2}{F_{z1} + F_{z2}}
$$

- 踏み込み足が浮いているあいだは Fz2 = 0 なので、全体の COP ＝ 後ろ足の COP
- 踏み込み足が着くと、全体の COP は後ろ足から踏み込み足へ、体重が乗るにつれて連続的に移っていく
- Fz が小さいプレート（20 N 未満）は重み 0 にする（COP がとび回るので）
- **割り算の前にフィルタをかける**（力とモーメントの両方に、m3 の Fz と同じ 30 Hz）。割ったあとの COP にフィルタをかけると、Fz が小さいときのとびが広がる

### デモ（`cop_step3_one_trial.m`）

本題につなげるため、S06 の Simple（Trial 8）と Go/Stop（Trial 10）を並べた（[定性評価メモ](../定性評価メモ.md)の代表試行）。

![Step 3](figure/step3_全体のCOP_S06.png)

- 上：平面図。灰色が各プレートの COP、色が全体の COP。印は ○ 動作開始・▲ フック頂点・□ 接地・◇ ループ最深点・星 ピーク
- 左下：全体の COP の x（+ が投手の向き）をピーク基準で。右下：両足の Fz

### 確かめること

1. 接地（□）までは、全体の COP は後ろ足のプレートの上にある
2. 接地のあと、全体の COP は 0.1〜0.2 s で後ろ足から踏み込み足へ大きく動く（体重移動）
3. 動作開始（○）のあと、全体の COP は**捕手側に 100 mm くらい動いてから**しばらく止まる。なぜか考えてみる（踏み出すために後ろ足に体重を乗せている？）
4. 2 つの試行で、構えたときの COP の x が違う（Simple 約 335 mm、Go/Stop 約 220 mm）。立つ位置が試行ごとに違うということ
5. Go/Stop の試行では、フック頂点（▲）が接地（□）のあとに来ている（定性評価メモの 3. と同じ）

### 本題とのつながり

HT のあいだ（○ → ▲）の COP の動きが、本題で見たいところ。「捕手側にどれだけ動くか」「そこにどれだけ留まるか」が、条件で違うかもしれない。

---

## Step 4：COP を読むときの注意

### 4.1 COP と重心の関係

- 重心が前に加速するのは、**COP が重心の真下より後ろにあるとき**（体が前に倒れるのと同じ）。立っている人を倒立振子と見ると、重心の水平の加速度はおおよそ (g / 重心の高さ) × (重心 − COP) に比例する
- なので、COP が捕手側に動く（Step 3 の 3.）のは、重心を投手側へ動かし始めるための準備とも読める
- 「体重移動」には 2 つの意味がある。混ぜないように書く
  - **両足への荷重の配分**（Fz の割合）
  - **重心の移動**（体そのものが前に動く）
- COP は前者に近く、重心そのものではない。重心の動きを床反力から求めるには、**水平の力 ÷ 体重（質量）で重心の加速度**が分かるので、それを時間で積分すると重心の速度になる（Fx1 + Fx2 を使う）。構えで静止しているところから積分すれば、ずれ（ドリフト）は小さい

### 4.2 力の向き（x3）

`load_qualisys_mat.m` のコメントのとおり、x3 の力は「ヒトが +x の向きに動く力を +Fx」にしてある。踏み込み足のプレートは x が大きい側にあるので、**+x が投手の向き**。踏み込み足の Fx が負 ＝ 体を捕手側に押し戻す力（ブレーキ）、と読める。

### 4.3 そのほかの注意

- **Fz が小さいときの COP は信用しない**：割り算なので、少しのノイズで大きくとぶ（しきい値を決める。Step 3 は 20 N）
- **立つ位置が試行ごとに違う**：COP の位置そのものより、構えたとき（動作開始の前）からの**動いた量**で比べる
- **y の向き**：打席の左右で y の向きが逆になる被験者がいる（Fy と同じ）。被験者をまたいで y を比べるときは向きをそろえる

---

## Step 5：本題で使う指標を決める（候補、相談して決める）

本題の問い：Go/Stop で HT が長いあいだに、体重はどう動いているか。

| 候補                                                        | 何が分かるか                                         |
| ----------------------------------------------------------- | ---------------------------------------------------- |
| 動作開始 → フック頂点の、COP の x の最も捕手側までの移動量 | 踏み出しの前にどれだけ後ろ足に体重を乗せるか         |
| その位置にいる時間                                          | 「ためて待つ」時間が長いか                           |
| フック頂点の時点の全体の COP（後ろ足 → 踏み込み足の何 %）  | バットが動き出すとき、体重移動がどこまで進んでいるか |
| 重心の速度（Fx1 + Fx2 の積分）のフック頂点の時点の値        | バットが動き出すとき、体がどれだけ前に動いているか   |

---

## コード

各スクリプトを、ファイル名のとおり `COP勉強/code/` に保存する。動作は 2026-12-10 に MATLAB R2026a で確かめた（プロジェクト外の作業用フォルダで実行。図は `figure/` のもの）。

### cop_step1_concept.m

```matlab
% cop_step1_concept.m
%
% 【学習目標】COP（圧力中心）は「足の裏にかかる力の重み付き平均の位置」であることを、
%            作った数値で確かめる
% 【内容】
%   足の裏を 3 点（かかと・母趾球・つま先）で床を押すものとして、
%   3 点の力の配分を変えたときに COP がどこに来るかを描く
% 【実行方法】このファイルを COP勉強/code/ に置き、MATLAB の現在のフォルダを COP勉強/code/ にして実行
% -----------------------------------------------------------------------

clear ; close all ; clc

% 足の裏の 3 点の位置 [mm]（x：かかと → つま先の向き）
xPoint = [0 180 240] ;            % かかと・母趾球・つま先
namePoint = {'かかと', '母趾球', 'つま先'} ;

% 3 点の力の配分 [N]（合計はどれも 700 N ＝ 体重 約 71 kg）
FzCase = [ 500 150  50 ;          % かかと寄りに立つ
           250 350 100 ;          % まんなか
            50 450 200 ] ;        % つま先寄りに立つ
nameCase = {'かかと寄り', 'まんなか', 'つま先寄り'} ;

figure('Name', 'Step 1：COP は力の重み付き平均', 'Color', 'w', 'Position', [100 100 800 600]) ;
for k = 1:3
    Fz  = FzCase(k,:) ;
    cop = sum(Fz .* xPoint) / sum(Fz) ;     % ← COP の定義：Σ(Fi × xi) / ΣFi

    subplot(3,1,k) ; hold on
    plot([-30 270], [0 0], 'k-', 'LineWidth', 6, 'Color', [0.85 0.85 0.85]) ;   % 足の裏
    for i = 1:3
        quiver(xPoint(i), Fz(i)/1000, 0, -Fz(i)/1000, 0, 'LineWidth', 2, 'MaxHeadSize', 0.4, 'Color', [0.3 0.3 0.8]) ;
        text(xPoint(i), Fz(i)/1000 + 0.08, sprintf('%s\n%d N', namePoint{i}, Fz(i)), 'HorizontalAlignment', 'center') ;
    end
    plot(cop, 0, 'rp', 'MarkerSize', 16, 'MarkerFaceColor', 'r') ;
    text(cop, -0.15, sprintf('COP = %.0f mm', cop), 'Color', 'r', 'HorizontalAlignment', 'center') ;
    xlim([-40 280]) ; ylim([-0.3 0.75]) ; yticks([]) ;
    title(nameCase{k}) ; xlabel('足の長さの向きの位置 [mm]') ;
end

% 【確かめること】
%  1. 合計の力（700 N）は同じなのに、配分が変わると COP が動く
%  2. COP は、力が大きい点の近くに来る（重み付き平均だから）
%  3. 力がかかっていない場所（足の外）には COP は来ない
```

### cop_step2_from_moment.m

```matlab
% cop_step2_from_moment.m
%
% 【学習目標】フォースプレートは、力（Fx・Fy・Fz）とモーメント（Mx・My）から COP を計算している
%            ことを、自分で計算して Qualisys が出した COP と比べて確かめる
% 【データ】Qualisys の書き出しファイル（04_Data）の 1 試行：S06 の Simple
%           Force(p).Force・Moment・COP・ForcePlateLocation を使う（x3 には COP が残っていない）
% 【実行方法】このファイルを COP勉強/code/ に置き、MATLAB の現在のフォルダを COP勉強/code/ にして実行
% -----------------------------------------------------------------------

clear ; close all ; clc

scriptFolder  = fileparts(mfilename('fullpath')) ;
projectFolder = fullfile(scriptFolder, '..', '..', '..', '..') ;   % code → COP勉強 → 003_Force波形 → sandbox_new → Project002
fileName = fullfile(projectFolder, 'Experiments', 'Main experiments', '04_Data', 'S06', 'S06_simple0003.mat') ;

S = load(fileName) ; f = fieldnames(S) ; Q = S.(f{1}) ;   % 変数名はファイルごとに違うので、中身を取り出す

z0 = 0.003 ;      % モーメントの原点から見た、プレートの表面の高さ [m]（このデータで推定した値。Step 2 の説明を参照）
plateName = {'プレート 1（後ろ足）', 'プレート 2（踏み込み足）'} ;

figure('Name', 'Step 2：モーメントから COP を計算', 'Color', 'w', 'Position', [100 100 1100 650]) ;
for p = 1:2
    P  = Q.Force(p) ;
    F  = P.Force' ;    % [Fx Fy Fz] [N]（Qualisys のまま：プレートが受ける力）
    M  = P.Moment' ;   % [Mx My Mz] [N·m]（プレートの中心まわり）
    C  = P.COP' ;      % Qualisys が計算した COP [mm]（実験室の座標）
    c0 = mean(P.ForcePlateLocation, 1) ;   % プレートの中心 [mm]（4 隅の平均）

    % ← ここが Step 2 の本題：M = r × F を r について解く（中心からのずれ [m] → ×1000 で mm）
    copX = c0(1) + 1000 * (z0*F(:,1) - M(:,2)) ./ F(:,3) ;
    copY = c0(2) + 1000 * (M(:,1) + z0*F(:,2)) ./ F(:,3) ;

    ok = abs(F(:,3)) > 50 ;   % 鉛直の力が小さい（足が乗っていない）ときは比べない
    t  = (0:size(F,1)-1)' / P.Frequency ;

    subplot(2,2,p) ; hold on
    plot(t, C(:,1), 'k-', 'LineWidth', 3) ;
    plot(t(ok), copX(ok), 'r.', 'MarkerSize', 4) ;
    title(sprintf('%s：COP の x', plateName{p})) ; xlabel('時間 [s]') ; ylabel('COP x [mm]') ;
    legend({'Qualisys の COP', '自分で計算'}, 'Location', 'best') ;

    subplot(2,2,p+2) ; hold on
    plot(t, -F(:,3), 'b-') ;   % 体を押す向きを正にして描く
    yline(50, 'k:') ;
    title(sprintf('%s：鉛直の力', plateName{p})) ; xlabel('時間 [s]') ; ylabel('Fz [N]') ;

    fprintf('%s：Qualisys の COP との差の最大  x %.2f mm, y %.2f mm（|Fz| > 50 N の %d サンプル）\n', ...
        plateName{p}, max(abs(copX(ok)-C(ok,1))), max(abs(copY(ok)-C(ok,2))), sum(ok)) ;
end

% 【確かめること】
%  1. 自分で計算した COP（赤）が、Qualisys の COP（黒）と重なる
%  2. 踏み込み足が浮いているとき（Fz が 0 に近い）は、COP がとび回るか、プレートの中心の値になる
%  3. z0 を 0 にすると、差が 2 mm くらいまで増える（表面の高さの補正の大きさ）
```

### cop_step3_one_trial.m

```matlab
% cop_step3_one_trial.m
%
% 【学習目標】2 枚のプレートの COP を合わせた「全体の COP」を計算し、スイング中にどう動くかを見る。
%            本題（Go/Stop で HT が長いあいだに体重がどう動くか）につなげるため、
%            S06 の Simple と Go/Stop の 1 試行ずつを並べる
% 【データ】x3（Force1・Force2・Moment1・Moment2・FPLocation1・FPLocation2）、
%           x8 の TrialTable（局面の時点）
% 【実行方法】このファイルを COP勉強/code/ に置き、MATLAB の現在のフォルダを COP勉強/code/ にして実行
% -----------------------------------------------------------------------

clear ; close all ; clc

scriptFolder   = fileparts(mfilename('fullpath')) ;
projectFolder  = fullfile(scriptFolder, '..', '..', '..', '..') ;   % code → COP勉強 → 003_Force波形 → sandbox_new → Project002
analysisFolder = fullfile(projectFolder, 'Experiments', 'Main experiments', '03_Analysis') ;

subject   = 6 ;
caseList  = {'simple', 8 ; 'gostop', 10} ;   % 条件と試行番号（定性評価メモの代表試行）
condOrder = {'free', 'simple', 'gonogo', 'gostop'} ;   % x3 の DataArray の列の並び
colCase   = [0.20 0.45 0.80 ; 0.85 0.30 0.20] ;
z0     = 0.003 ;    % モーメントの原点から見たプレートの表面の高さ [m]（Step 2）
FzMin  = 20 ;       % これより鉛直の力が小さいプレートは COP を計算しない [N]
fc     = 30 ;       % フィルタの遮断周波数 [Hz]（m3 の Fz と同じ）

S = load(fullfile(analysisFolder, 'x3_DataChecked', sprintf('Data%02d.mat', subject)), 'DataArray') ;
load(fullfile(analysisFolder, 'x8_StatTable', 'StatTable.mat'), 'TrialTable') ;

figure('Name', 'Step 3：全体の COP', 'Color', 'w', 'Position', [60 60 1250 750]) ;
for k = 1:size(caseList,1)
    cond = caseList{k,1} ; trial = caseList{k,2} ;
    D  = S.DataArray(trial, strcmp(condOrder, cond)) ;
    fs = D.AnalogFs ;

    % --- 力とモーメント：末尾の NaN を切って 30 Hz でフィルタ（COP は割り算なので、先にフィルタする）
    X = [D.Force1 D.Moment1 D.Force2 D.Moment2] ;
    X = X(1:find(~any(isnan(X),2), 1, 'last'), :) ;
    [b, a] = butter(2, fc/(fs/2)) ;
    X = filtfilt(b, a, X) ;
    F1 = X(:,1:3) ; M1 = X(:,4:6) ; F2 = X(:,7:9) ; M2 = X(:,10:12) ;

    % --- 各プレートの COP（x3 の力は向きが反転してあるので、Step 2 の式の符号が変わる）
    [cop1, w1] = plateCOP(F1, M1, mean(D.FPLocation1,1), z0, FzMin) ;
    [cop2, w2] = plateCOP(F2, M2, mean(D.FPLocation2,1), z0, FzMin) ;

    % --- 全体の COP ＝ 2 枚の COP を、それぞれの鉛直の力で重み付けした平均
    %     （足が乗っていないプレートは重み 0。NaN を 0 にしてから足し合わせる）
    c1 = cop1 ; c1(w1==0,:) = 0 ;
    c2 = cop2 ; c2(w2==0,:) = 0 ;
    copAll = (c1 .* w1 + c2 .* w2) ./ (w1 + w2) ;

    % --- 局面の時点（サンプル番号）：x8 の TrialTable から
    r = TrialTable(TrialTable.Subject==subject & TrialTable.Condition==cond & TrialTable.Trial==trial, :) ;
    fsM   = D.FrameRate ;
    iCue  = round(r.TCueMarker / fsM * fs) ;
    iOn   = r.SwingOnsetForce ;
    iPk   = round(r.TPeakVelTop / fsM * fs) ;
    iLp   = iPk - round(r.AccelTime_ms) ;
    iHk   = iLp - round(r.LoopTime_ms) ;
    iFC   = iCue - 1 + find(F2(iCue:end,3) > 50, 1) ;   % 踏み込み足接地（簡易：Fz2 が 50 N を超えた点）
    ev    = [iOn iHk iFC iLp iPk] ;
    evName = {'動作開始', 'フック頂点', '接地', 'ループ最深点', 'ピーク'} ;
    evMark = {'o', '^', 's', 'd', 'p'} ;

    t  = ((1:size(X,1))' - iPk) / fs ;   % ピークを 0 にした時間 [s]
    win = iCue-200 : iPk+100 ;

    % 上段：平面図（プレートの枠と COP の軌跡）
    subplot(2,2,k) ; hold on ; axis equal
    drawPlate(D.FPLocation1) ; drawPlate(D.FPLocation2) ;
    plot(cop1(win,1), cop1(win,2), '-', 'Color', [0.6 0.6 0.6]) ;
    plot(cop2(win,1), cop2(win,2), '-', 'Color', [0.6 0.6 0.6]) ;
    plot(copAll(win,1), copAll(win,2), '-', 'Color', colCase(k,:), 'LineWidth', 2) ;
    for e = 1:numel(ev)
        plot(copAll(ev(e),1), copAll(ev(e),2), evMark{e}, 'MarkerSize', 9, ...
            'MarkerFaceColor', colCase(k,:), 'MarkerEdgeColor', 'k') ;
    end
    title(sprintf('S%02d %s Trial %d：COP（灰：各プレート、色：全体）', subject, cond, trial), 'Interpreter', 'none') ;
    xlabel('x [mm]（+：投手の向き）') ; ylabel('y [mm]') ;

    % 下段：全体の COP の x と、両足の鉛直の力（ピーク基準）
    subplot(2,2,3) ; hold on
    plot(t(win), copAll(win,1), '-', 'Color', colCase(k,:), 'LineWidth', 2) ;
    for e = 1:numel(ev)
        plot(t(ev(e)), copAll(ev(e),1), evMark{e}, 'MarkerSize', 9, 'MarkerFaceColor', colCase(k,:), 'MarkerEdgeColor', 'k') ;
    end
    subplot(2,2,4) ; hold on
    plot(t(win), F1(win,3)/r.BWest_N, '--', 'Color', colCase(k,:)) ;
    plot(t(win), F2(win,3)/r.BWest_N, '-',  'Color', colCase(k,:), 'LineWidth', 1.5) ;
end
subplot(2,2,3) ; xlabel('ピークからの時間 [s]') ; ylabel('全体の COP の x [mm]') ;
title('全体の COP の x（○ 動作開始・▲ フック頂点・□ 接地・◇ ループ最深点・星 ピーク）') ; xlim([-1 0.1]) ; grid on
subplot(2,2,4) ; xlabel('ピークからの時間 [s]') ; ylabel('Fz [BW]') ; title('鉛直の力（破線：後ろ足、実線：踏み込み足）') ; xlim([-1 0.1]) ; grid on
legend({'Simple 後ろ足', 'Simple 踏み込み足', 'Go/Stop 後ろ足', 'Go/Stop 踏み込み足'}, 'Location', 'west') ;

% 【確かめること】
%  1. 踏み込み足が着くまでは、全体の COP ＝ 後ろ足の COP（踏み込み足の重みが 0）
%  2. 接地のあと、全体の COP は後ろ足から踏み込み足へ向かって動く（体重移動）
%  3. Simple と Go/Stop で、フック頂点（▲）のときに全体の COP がどこにあるか


%% ローカル関数
function [cop, w] = plateCOP(F, M, c0, z0, FzMin)
% x3 の力（体が受ける向き、Fz は正）とモーメント（Qualisys のまま）から COP [mm] を計算する
% Step 2 の式の F を −F に置きかえたもの（x3 は力だけ符号を反転していて、モーメントはそのまま）
cop = [c0(1) + 1000 * ( M(:,2) + z0*F(:,1)) ./ F(:,3), ...
       c0(2) + 1000 * (-M(:,1) + z0*F(:,2)) ./ F(:,3)] ;
w = F(:,3) ;
small = w < FzMin ;
cop(small,:) = NaN ;
w(small) = 0 ;
end

function drawPlate(L)
% プレートの 4 隅（FPLocation）を結んで枠を描く
plot(L([1:4 1],1), L([1:4 1],2), 'k-') ;
end
```

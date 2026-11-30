# MATLABグラフ作成セミナー（2026-11-30）

レポート・論文で使えるグラフを、MATLABで作るための教材です。
演習ファイル、解答例、グラフ集、Excelからグラフを作る配布コードが入っています。

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=wasedaMATLAB/20261130_GraphSeminar&file=exercise.mlx)

上のボタンを押すと、MATLAB Online で演習ファイル（`exercise.mlx`）が開きます。

## ファイル

| ファイル | 内容 |
|---|---|
| `exercise.mlx` | 演習。コードを書き込みながら進める |
| `answer.mlx` | 演習の解答例 |
| `graph_gallery.mlx` | 「MATLABでこんなグラフが作れる」サンプル集（16種類） |
| `plot_excel_graph.m` | Excelの列データから、レポート用・論文用のグラフを作る配布コード |
| `data.xlsx` | 演習・コードで使うサンプルデータ（6シート） |
| `m_versions/` | 上の3つの `.mlx` を `.m` にしたもの（`.mlx` が開けない場合に使う） |

## 使い方

1. 上の **Open in MATLAB Online** ボタンを押す（MathWorks アカウントでログイン）。
   ボタンで開けない場合は、右上の緑の「Code」→「Download ZIP」でダウンロードし、
   MATLAB Online の「アップロード」でZIPを上げて、右クリックで展開する。すべてのファイルを同じフォルダに置く。
2. `exercise.mlx` を開き、上から順にセクションを実行する（Ctrl + Enter）。
3. 終わったら `answer.mlx` と見比べる。

`data.xlsx` は、`.mlx` や `.m` と同じフォルダに置いてください。

## 演習の内容

| 演習 | 内容 |
|---|---|
| 準備・演習0 | データの読み込み（`readtable`）と、基本の計算の確認 |
| 演習1 | 基本のプロット（`plot`、`hold on`、ラベル、凡例、軸の範囲） |
| 演習2 | 最小二乗フィッティング（`polyfit`、`polyval`） |
| 演習3 | いろいろなグラフ（棒グラフ、2軸グラフ、ヒストグラム、散布図、箱ひげ図） |
| 演習4 | 対数軸 |
| 演習5 | レポート用に仕上げて保存（`exportgraphics`） |
| 発展 | 複数のグラフを並べる、配布コードで作る、自分のデータで作る |

## plot_excel_graph.m

Excelの列データを読み込んで、グラフを作ります。「設定」の部分だけ書き換えて実行します。

- `preset = "report"`：レポート向け。枠線なし、内向き目盛、白抜きマーカー＋中心に黒点、格子なし。`graph.png` を保存。
- `preset = "lab"`：論文向け。プロットエリア 7 cm × 5 cm、黒枠 0.75 pt、内向き目盛、Arial 10 pt、線 1.5 pt、マーカー 5 pt、色は紺・赤・黒。`graph.pdf`（ベクタ）と `graph.png`（600 dpi）を保存。
- `preset = "custom"`：スクリプト内の「書式」の値をそのまま使う。

投稿先の指定がある場合は、そちらを優先してください。
Excelでファイルを開いたままだと読み込みエラーになることがあるので、閉じてから実行してください。

## サンプルデータについて

`data.xlsx` の値は、演習用に作ったサンプルです。実際の測定値・統計値ではありません。

## 動作環境

MATLAB R2021a 以降（`readtable`、`exportgraphics`、`boxchart` を使用）。MATLAB Online でも動作します。

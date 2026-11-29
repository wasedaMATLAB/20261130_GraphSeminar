# 20261130_GraphSeminar


Excelの列データから、レポート用・論文用のグラフを作るMATLABスクリプトです。
「設定」の部分だけ書き換えて実行すると、体裁の整ったグラフが `graph.png`（論文用は `graph.pdf` も）として保存されます。

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=<GitHubユーザー名>/<リポジトリ名>&file=plot_excel_graph_v2.m)

## ファイル

| ファイル | 内容 |
|---|---|
| `plot_excel_graph_v2.m` | グラフ作成スクリプト本体 |
| `data.xlsx` | サンプルデータ（実験値7点、計算値13点） |

## 使い方

1. 上の **Open in MATLAB Online** ボタンを押す（MathWorksアカウントでログイン）。
   手元のMATLABで使う場合は、2つのファイルを同じフォルダに置く。
2. `plot_excel_graph_v2.m` の「設定」だけを書き換える。
   - `file`：Excelファイル名
   - `preset`：`"report"` / `"lab"` / `"custom"`
   - `S(end+1) = struct(...)`：1行が1本の系列（シート・x列・y列・凡例名・線か点か・マーカー形状）
   - `xLabelText` / `yLabelText`：軸ラベル（空なら1行目の列名）
   - `xLim` / `yLim`：軸の範囲（空なら自動）
3. 実行する。Excelでファイルを開いたままだと読み込みエラーになることがあるので、閉じてから実行する。

## プリセット

- `report`：レポート向け。枠線なし、内向き目盛、白抜きマーカー＋中心に黒点、格子なし。
- `lab`：論文向け。プロットエリア 7 cm × 5 cm、黒枠 0.75 pt、内向き目盛、Arial 10 pt、線 1.5 pt、マーカー 5 pt、色は紺・赤・黒。`graph.pdf`（ベクタ）と `graph.png`（600 dpi）を保存する。
- `custom`：スクリプト内の「書式」の値をそのまま使う。

論文用の体裁は、図表作成のガイドラインに沿った一例です。投稿先の指定がある場合は、そちらを優先してください。

## 動作環境

MATLAB R2021a 以降（`readtable`、`exportgraphics` を使用）。MATLAB Online でも動作します。

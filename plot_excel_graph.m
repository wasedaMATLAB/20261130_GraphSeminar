%% plot_excel_graph.m
% Excelの列データを読み込み，用途に合わせた体裁でグラフ化する．
%
%   preset = "report" : レポート用（枠線なし・内向き目盛・白抜きマーカー＋中心に黒点・格子なし）
%   preset = "lab"    : 研究室・論文用（草鹿研「図表作成時の注意事項」準拠：
%                       プロットエリア 7 cm × 5 cm，黒枠 0.75 pt，内向き目盛，Arial，
%                       線 1.5 pt，マーカー 5 pt，色は紺・赤・黒，2本目以降は破線）
%   preset = "custom" : 下の「書式」の値をそのまま使う
%
% 使い方：
%   1. 「設定」の部分だけ書き換える（Excelファイル名・列番号・系列の種類・preset）
%   2. 実行する（Excelを開いたままだと読み込みエラーになることがあります）
%
% サンプルデータ：data.xlsx の1枚目のシート（cooling）。A,B列＝実験値，C,D列＝計算値
%
% 列番号：A列=1, B列=2, C列=3, ...
% type  ："marker"（点だけ）／"line"（線だけ）
%
% ※ MATLAB R2021a 以降を想定（readtable, exportgraphics を使用）

clear variables; close all;

%% ===== 設定（ここだけ編集） =====================================
file  = "data.xlsx";      % Excelファイル名（このm-fileと同じフォルダに置く）
hasHeader = true;         % 1行目が列名なら true（軸ラベルの自動取得にも使う）
preset = "report";        % "report" / "lab" / "custom"

% --- 系列の定義：1行=1本．A列がx, B列がyなら下の1行目だけでOK ---
%        シート  x列  y列  凡例名      種類      マーカー形状
S = struct("sheet",{}, "xcol",{}, "ycol",{}, "name",{}, "type",{}, "shape",{});
S(end+1) = struct("sheet",1, "xcol",3, "ycol",4, "name","計算値", "type","line",   "shape","");
S(end+1) = struct("sheet",1, "xcol",1, "ycol",2, "name","実験値", "type","marker", "shape","o");
% 例：E,F列にもう一つ実験値（三角）を追加する場合（コメントを外す）
% S(end+1) = struct("sheet",1, "xcol",5, "ycol",6, "name","実験値2","type","marker", "shape","^");

% --- 軸ラベル（"" なら Excel 1行目の列名を使う．hasHeader=false なら空欄） ---
% lab では英語・単位に括弧を付けない例："Time min"，"Temperature K"
xLabelText = "";          % 例："時間 \it t\rm min"
yLabelText = "";          % 例："温度 \itT\rm °C"
xLim = [];                % 例：[0 80]　空 [] なら 0 から自動
yLim = [];                % 例：[0 6]

% --- 凡例（lab：凡例の各項目に単位は書かず，単位は題名として1箇所に書く） ---
legendPos   = "northwest";   % 凡例位置．不要なら "none"
legendTitle = "";            % 例："Temp. K"

% --- 書式（preset="custom" のときだけ使われる） ---
fontName     = "Arial";
fontSize     = 18;
legendSize   = 16;
axisLineW    = 1.2;
lineW        = 1.5;
markerSize   = 11;
dotSize      = 3.5;

% --- 保存 ---
saveFigure = true;
saveName   = "graph";   % report: graph.png ／ lab: graph.pdf（ベクタ）と graph.png
% =================================================================

%% プリセットの展開
labCm      = [];                 % 空でなければ，プロットエリアを cm で固定する
useColor   = false;              % 色を使うか
hollow     = true;               % 白抜きマーカー＋中心の黒点にするか
boxOn      = false;              % 上・右の枠線を表示するか
switch lower(string(preset))
    case "report"
        % 既定の値（上の書式欄）を使わず，レポート向けの値を使う
        fontName = "Arial"; fontSize = 18; legendSize = 16;
        axisLineW = 1.2; lineW = 1.5; markerSize = 11; dotSize = 3.5;
    case "lab"
        fontName = "Arial"; fontSize = 10; legendSize = 10;   % 本文と同じ大きさにそろえる
        axisLineW = 0.75; lineW = 1.5; markerSize = 5; dotSize = 0;
        labCm    = [7 5];        % プロットエリア 幅 × 高さ [cm]（5 cm × 5 cm にしてもよい）
        useColor = true; hollow = false; boxOn = true;
    case "custom"
        % 書式欄の値をそのまま使う
    otherwise
        error("preset は ""report"" / ""lab"" / ""custom"" のいずれかにしてください");
end
palette    = [0.00 0.10 0.45;    % 紺
              0.80 0.00 0.10;    % 赤
              0.00 0.00 0.00];   % 黒
lineStyles = ["-", "--", "-.", ":"];

%% データ読み込み
sheetCache = containers.Map("KeyType","double","ValueType","any");
for k = 1:numel(S)
    sh = S(k).sheet;
    if ~isKey(sheetCache, sh)
        sheetCache(sh) = readtable(file, "Sheet", sh, ...
            "VariableNamingRule","preserve", "ReadVariableNames", hasHeader);
    end
    T  = sheetCache(sh);
    xy = [T{:, S(k).xcol}, T{:, S(k).ycol}];
    xy = xy(all(isfinite(xy), 2), :);          % 空セル・NaNを除去
    S(k).x = xy(:,1);
    S(k).y = xy(:,2);
end

% 軸ラベルの自動取得（先頭系列の列名）
if hasHeader
    % readtableは重複する列名に「_1」を自動付加するため，1行目をそのまま読む
    hdr = readcell(file, "Sheet", S(1).sheet, "Range", "1:1");
    if strlength(xLabelText) == 0, xLabelText = string(hdr{S(1).xcol}); end
    if strlength(yLabelText) == 0, yLabelText = string(hdr{S(1).ycol}); end
end

%% 作図
if isempty(labCm)
    fig = figure("Color","w", "Position",[100 100 760 560]);
    ax  = axes(fig);
else
    marL = 1.7; marB = 1.4; marR = 0.5; marT = 0.5;      % 余白 [cm]
    fig = figure("Color","w", "Units","centimeters", ...
        "Position",[3 3 labCm(1)+marL+marR labCm(2)+marB+marT]);
    ax  = axes(fig, "Units","centimeters");
    ax.InnerPosition = [marL marB labCm(1) labCm(2)];    % プロットエリアを固定
end
hold(ax, "on");

legendHandles = gobjects(0);
legendNames   = strings(0);

% 先に線，後からマーカーを描く（マーカーが線を隠し，線がマーカーを貫通しない）
order = [find([S.type] == "line"), find([S.type] == "marker")];
nLine = 0;  nMark = 0;
for k = order
    if S(k).type == "line"
        nLine = nLine + 1;
        if useColor
            c  = palette(mod(nLine-1, size(palette,1)) + 1, :);
            ls = lineStyles(mod(nLine-1, numel(lineStyles)) + 1);
        else
            c = [0 0 0];  ls = "-";
        end
        h = plot(ax, S(k).x, S(k).y, "LineStyle",ls, "Color",c, "LineWidth", lineW);
        legendHandles(end+1) = h;            %#ok<SAGROW>
        legendNames(end+1)   = S(k).name;    %#ok<SAGROW>
    else
        nMark = nMark + 1;
        if useColor
            c = palette(mod(nMark-1, size(palette,1)) + 1, :);
        else
            c = [0 0 0];
        end
        if hollow
            face = "w";
        else
            face = c;
        end
        h = plot(ax, S(k).x, S(k).y, S(k).shape, "LineStyle","none", ...
            "Color",c, "MarkerFaceColor",face, "MarkerEdgeColor",c, ...
            "LineWidth", 1.0, "MarkerSize", markerSize);
        if hollow && dotSize > 0
            % 中心の黒点（凡例には出さない）
            d = plot(ax, S(k).x, S(k).y, "o", "LineStyle","none", ...
                "MarkerFaceColor","k", "MarkerEdgeColor","k", "MarkerSize", dotSize);
            d.Annotation.LegendInformation.IconDisplayStyle = "off";
        end
        legendHandles(end+1) = h;            %#ok<SAGROW>
        legendNames(end+1)   = S(k).name;    %#ok<SAGROW>
    end
end
hold(ax, "off");

%% 体裁
if boxOn, boxState = "on"; else, boxState = "off"; end
set(ax, "FontName",fontName, "FontSize",fontSize, ...
    "Box",boxState, "TickDir","in", "LineWidth",axisLineW, ...
    "XColor","k", "YColor","k", ...      % 枠線・目盛は黒（グレーにしない）
    "Color","none", ...                  % 軸エリアの塗りつぶしなし
    "XGrid","off", "YGrid","off", "XMinorGrid","off", "YMinorGrid","off", ...
    "Layer","top");

xlabel(ax, xLabelText, "FontName",fontName, "FontSize",fontSize);
ylabel(ax, yLabelText, "FontName",fontName, "FontSize",fontSize);
title(ax, "");                          % 図のタイトルは図の下に Word 側で付ける

% 軸範囲（指定なしなら 0 から，データ最大値の少し先まで）
allx = vertcat(S.x);  ally = vertcat(S.y);
if isempty(xLim), xLim = [min(0,min(allx)), niceMax(max(allx))]; end
if isempty(yLim), yLim = [min(0,min(ally)), niceMax(max(ally))]; end
xlim(ax, xLim);  ylim(ax, yLim);

% 目盛の指数表示：report は実数のまま．lab は10000以上を指数にする（MATLAB既定）
if lower(string(preset)) ~= "lab"
    ax.XAxis.Exponent = 0;
    ax.YAxis.Exponent = 0;
end

% 凡例（アンダーバーを使わない・各項目に単位を書かない）
if legendPos ~= "none"
    lg = legend(ax, legendHandles, legendNames, "Location",legendPos, ...
        "FontName",fontName, "FontSize",legendSize, "Box","off");
    lg.Color = "none";
    if strlength(legendTitle) > 0
        lg.Title.String = legendTitle;
        lg.Title.FontWeight = "normal";
    end
end

%% 保存
if saveFigure
    if isempty(labCm)
        exportgraphics(fig, saveName + ".png", "Resolution",300, "BackgroundColor","white");
    else
        % Word に貼るときは縮小しない（100%）．LaTeX なら pdf が便利
        exportgraphics(fig, saveName + ".pdf", "ContentType","vector", "BackgroundColor","white");
        exportgraphics(fig, saveName + ".png", "Resolution",600, "BackgroundColor","white");
    end
end

%% ローカル関数（スクリプトの末尾に置く）
function m = niceMax(v)
% 最大値より少し大きい「キリのいい値」を返す（例：5.6 → 6，83 → 90）
    if v <= 0, m = 1; return; end
    e = 10^floor(log10(v));
    f = v / e;
    steps = [1 1.2 1.5 2 2.5 3 4 5 6 8 10 12];
    m = steps(find(steps >= f*1.02, 1)) * e;
end

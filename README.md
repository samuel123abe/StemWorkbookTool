# 理工系問題集 電子書籍変換ツール（StemWorkbookTool）

Markdown（`.md` / `.txt`）で書いた **数学・物理・化学・情報・工学などの理工系問題集** を、**Kindle / Kobo / タブレット** で快適に勉強できる **横書き EPUB3 / Kobo専用 KEPUB（`.kepub.epub`） / AZW3 / KFX / 画面サイズ別 PDF** へ一括変換する Windows 用ツールです。

* **LaTeX 数式を高品質に自動変換**：
  * **Pandoc** が入っている環境では `pandoc --mathml` と同じ高精度な標準 MathML 変換を自動で実行（EPUB / KEPUB / AZW3 / KFX で綺麗に描画）
  * **Pandoc 未導入の環境**でも、組み込みの LaTeX → MathML コンバーターが自動動作するため追加ソフトなしで使用可能
  * **PDF** はオンライン時に **KaTeX**（LaTeX フォント品質）、オフライン時は標準 MathML で自動描画
* **問題集専用の5つの解答レイアウト**：電子書籍リーダーで「ページをめくるまで答えが見えない（次ページ解答）」や、「章末・巻末まとめ解答（問題⇔解答の相互リンク付き）」を1行の設定で切替
* **Kindle / Kobo 電子ペーパー最適化**：ページめくり時のチラつき・残像を防ぐ**完全白地＋高コントラスト枠線**を初期設定に採用（`GRAY_SHADING=1` でタブレット向けの薄いグレー塗りつぶしも選択可能）。問題枠・定理ボックス・表・コードブロック・図表の自動埋め込みに対応
* **Calibre 自動連携＆スキップ**：Calibre が入っていれば AZW3 / KFX / MOBI も同時出力（未導入時は警告を出して該当形式のみスキップ）

---

## 同梱ファイル

* `理工系問題集変換.bat` …… 実行用ファイル（ダブルクリック、または原稿／フォルダをドラッグ＆ドロップ）
* `settings.txt` …… 出力形式・解答配置モード・文字サイズ・余白などの設定ファイル
* `converter.ps1` …… 変換処理の本体（編集不要）
* `sample_workbook.md` …… 動作確認用の軽量サンプル（全4問：数学・物理・化学・情報）
* `sample_workbook_grad20.md` …… 大学院レベル総合サンプル（全5章・20問・数式664箇所・詳細解説付き）
* `README.md` / `LICENSE` / `.gitignore`

※動作確認が終わったら、サンプルファイル2つは削除してご自身の `.md` / `.txt` 原稿を入れてお使いください。

---

## 使い方（インストール不要）

1. GitHub の **Releases** から配布 ZIP（`StemWorkbookTool_GitHub_v1.7.zip` 等）をダウンロードし、好きなフォルダへ**すべて展開**します。
2. 以下のどちらかの方法で変換します。
   * **ドラッグ＆ドロップ**：問題集ファイル（`.md` / `.txt` またはフォルダ）を `理工系問題集変換.bat` にドロップ。
   * **フォルダ一括変換**：同じフォルダに問題集ファイルを入れて `理工系問題集変換.bat` をダブルクリック。
3. `output` フォルダ内に形式・サイズ別で書き出されます。

※通常の Markdown（`:::problem` 等のブロックを使わない一般的な `.md` ファイル）もそのまま数式付き電子書籍へ変換できます。

```text
output/
├── epub/             # 横書き EPUB3（MathML数式・目次・画像同梱）
├── kepub/            # Kobo専用 KEPUB（.kepub.epub / Kobo端末で数式・リンク最適）
├── azw3/             # Kindle用 AZW3（DO_AZW3=1 & Calibre導入時）
├── kfx/              # Kindle用 KFX（Calibre + KFX Output導入時）
├── mobi/             # 旧Kindle用 MOBI（DO_MOBI=1 時）
├── html/             # ブラウザ確認用 単体HTML（DO_HTML=1 時）
├── pdf_6inch/        # 6インチ横書きPDF（Kindle無印 / Keyboard 3 / Kobo Clara）
├── pdf_7inch/        # 7インチ横書きPDF（Paperwhite / Oasis / Kobo Libra）
├── pdf_8inch/        # 8インチ横書きPDF（Kobo Sage 等）
├── pdf_10inch/       # 10インチ横書きPDF（Kindle Scribe / Kobo Elipsa / iPad）
├── pdf_phone/        # スマホ縦長PDF（DO_PDF_PHONE=1 時）
├── pdf_A5/           # A5判PDF（DO_PDF_A5=1 時）
├── pdf_B5/           # B5判PDF（理工系教科書サイズ / DO_PDF_B5=1 時）
└── pdf_A4/           # A4判PDF（印刷配布プリント用 / DO_PDF_A4=1 時）
```

---

## 問題集の書き方（Markdown + 専用ブロック記法）

通常の Markdown（見出し `#` / `##`、表、箇条書き、コードブロック、画像 `![図1](fig1.png)`、数式 `$...$` / `$$...$$`）に加えて、問題集専用のブロック記法が使えます。

````markdown
# 線形代数 演習問題集

## 第1章 固有値と対角化

:::theorem 固有多項式
正方行列 $A$ の固有値 $\lambda$ は $\det(A - \lambda E) = 0$ の解である。
:::

:::problem 問1（難易度：★★☆）
次の行列 $A$ の固有値を求めよ。
$$A = \begin{pmatrix} 4 & 1 \\ 2 & 3 \end{pmatrix}$$
:::

:::hint
$\det(A - \lambda E) = 0$ を展開して因数分解する。
:::

:::answer
$$\lambda = 2, \; 5$$
:::

:::solution
$(4 - \lambda)(3 - \lambda) - 2 = (\lambda - 2)(\lambda - 5) = 0$ より $\lambda = 2, 5$。
:::
````

### 使えるブロック一覧

| ブロック記法 | 用途 |
| :--- | :--- |
| `:::problem タイトル` | 問題ブロック（`:::question` / `:::q` も可） |
| `:::hint` | 直前の問題に紐づくヒント（`SHOW_HINT=0` で一括非表示可） |
| `:::answer` | 直前の問題に紐づく解答（配置は `ANSWER_MODE` に従う） |
| `:::solution` | 直前の問題に紐づく詳しい解説（`:::explanation` も可） |
| `:::theorem タイトル` | 定理・公式ボックス（二重枠で強調、`:::formula` も可） |
| `:::point タイトル` | 重要ポイント・注意ボックス（`:::note` も可） |
| `:::column タイトル` | 補足・コラムボックス |
| `[newpage]` / `===` | 任意の位置で強制改ページ |

---

## 選べる5つの解答配置モード（`settings.txt` の `ANSWER_MODE`）

| 設定値 | レイアウト動作 | おすすめ用途 |
| :--- | :--- | :--- |
| **`nextpage`**（初期値） | 問題の「次のページ」に解答・解説を配置 | Kindle / Kobo でページをめくるまで答えを見たくない暗記・演習 |
| **`end_of_book`** | 巻末に全問の解答を集約（**問題⇔解答の相互リンク付き**） | 市販の資格・受験問題集スタイル |
| **`end_of_chapter`** | 各章の末尾に解答を集約（**問題⇔解答の相互リンク付き**） | 単元ごとにまとめて答え合わせしたいとき |
| **`inline`** | 問題のすぐ下に続けて解答・解説を表示 | 例題集・参考書・講義ノート |
| **`hide`** | 解答・解説を出さず問題のみ出力 | 模擬テスト・確認テスト用冊子 |

※`ALSO_EXPORT_QUESTIONS_ONLY=1` にすると、通常の解答付きファイルに加えて「解答なしの問題専用ファイル（`*_questions`）」も同時出力できます。

---

## Kindle / Kobo で読むときのポイント

* **Kindle 端末の場合**：数式を綺麗に描画できる **`output/kfx/`（KFX）** または画面サイズ別 **PDF** を推奨します（初期設定では AZW3 を OFF にし、KFX のみを出力します。PC に Pandoc と Calibre＋KFX Output があれば自動で高精度変換されます）。
* **Kindle KFX で数式内の日本語が重なる場合の注意**：Kindle の KFX 数式エンジンの仕様上、数式内の `\text{...}` に日本語を含めると文字が重なることがあります。場合分けの条件などは `(n = 1, 3, 5, \dots)` や `\text{odd}` のような英数記号で書くか、日本語は数式の外へ記述してください。
* **Kobo 端末の場合**：`output/kepub/` の **`.kepub.epub`** を Kobo にコピーすると、数式や「→ 解答・解説へ」のタップ遷移が快適に動作します。
* **PDF で枠線と数式が重ならない広幅レイアウト＆自動縮小**：PDF の左右余白とボックス内側パディングを画面ギリギリまで広げて有効幅を最大化し、さらに初期設定（`PDF_MATH_AUTOFIT=1`）で枠線幅を超える長い数式を自動で縮小フィットさせます（原寸出力は `PDF_MATH_AUTOFIT=0`、枠線を上下線のみにしたい場合は `BOX_STYLE=simple` を選択可能）。

---

## よくある質問

* **「Windows によって PC が保護されました」と出た場合**：初回実行時に SmartScreen の警告が出ることがあります。「詳細情報」→「実行」で起動できます。
* **オフライン環境でも動きますか？**：はい。ネット接続がない場合でも、Pandoc（または組み込み MathML エンジン）で数式を描画して EPUB・KEPUB・PDF を生成します。
* **図やグラフを入れたい場合**：原稿と同じフォルダ（または `images/` 等）に画像を置き、Markdown で `![図1 回路図](images/circuit.png)` と書くだけで、EPUB・KEPUB・PDF すべてに自動で埋め込まれます。

---

## ライセンス

MIT License（改変・再配布自由です。詳細は `LICENSE` を参照してください）

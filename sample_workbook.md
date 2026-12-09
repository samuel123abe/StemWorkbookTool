# 理工系問題集 サンプル（数学・物理・化学・情報）

## 第1章　微分積分・線形代数

:::theorem 半角の公式と基本積分
三角関数の次数下げには次の公式を用いる。
$$\sin^2 x = \frac{1 - \cos 2x}{2}, \quad \cos^2 x = \frac{1 + \cos 2x}{2}$$
:::

:::problem 問1（定積分／難易度：★★☆）
次の定積分の値を求めよ。
$$I = \int_0^{\pi/2} \sin^2 x \, dx$$
:::

:::hint
半角の公式を用いて $\sin^2 x$ を $\cos 2x$ の1次式に変形する。
:::

:::answer
$$I = \frac{\pi}{4}$$
:::

:::solution
半角の公式より、
$$I = \int_0^{\pi/2} \frac{1 - \cos 2x}{2} \, dx = \left[ \frac{x}{2} - \frac{\sin 2x}{4} \right]_0^{\pi/2} = \frac{\pi}{4}$$
:::

:::problem 問2（固有値・行列式／難易度：★★☆）
次の $2 \times 2$ 行列 $A$ の固有値を求めよ。
$$A = \begin{pmatrix} 4 & 1 \\ 2 & 3 \end{pmatrix}$$
:::

:::hint
固有多項式 $\det(A - \lambda E) = 0$ を解く。
:::

:::answer
$$\lambda = 2, \; 5$$
:::

:::solution
特性方程式を立てると、
$$\det(A - \lambda E) = (4 - \lambda)(3 - \lambda) - 2 = \lambda^2 - 7\lambda + 10 = (\lambda - 2)(\lambda - 5) = 0$$
よって固有値は $\lambda = 2, 5$ である。
:::

## 第2章　物理・化学・情報工学

:::problem 問3（力学・エネルギー保存／難易度：★☆☆）
質量 $m$ の物体を高さ $h$ から静かに落下させたとき、地面に到達する直前の速さ $v$ を重力加速度 $g$ を用いて表せ。ただし空気抵抗は無視する。
:::

:::answer
$$v = \sqrt{2gh}$$
:::

:::solution
力学的エネルギー保存則より、初期の位置エネルギー $mgh$ がすべて運動エネルギー $\frac{1}{2}mv^2$ に変換される。
$$\frac{1}{2}mv^2 = mgh \implies v = \sqrt{2gh}$$
:::

:::problem 問4（化学平衡・アルゴリズム／難易度：★★☆）
次の可逆反応の平衡定数 $K_c$ の式を記し、さらに以下の表の計算量（最悪時間計算量）を答えよ。
$$\text{N}_2 + 3\text{H}_2 \rightleftharpoons 2\text{NH}_3$$

| アルゴリズム | 対象 | 特徴 |
| :--- | :--- | :--- |
| 二分探索 | ソート済み配列 | 探索範囲を毎回半分にする |
| マージソート | 配列全般 | 分割統治法による安定ソート |

```python
def binary_search(arr, target):
    lo, hi = 0, len(arr) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1
```
:::

:::answer
* 平衡定数：$K_c = \frac{[\text{NH}_3]^2}{[\text{N}_2][\text{H}_2]^3}$
* 二分探索：$O(\log n)$、マージソート：$O(n \log n)$
:::

:::solution
反応式の係数がそのまま濃度の指数になる。また二分探索は毎回探索区間が $1/2$ になるため $O(\log n)$、マージソートは分割の深さ $\log n$ ごとに $O(n)$ の併合を行うため $O(n \log n)$ である。
:::

:::point 確認が終わったら
`sample_workbook.md` を削除して、ご自身の Markdown（`.md` / `.txt`）問題集ファイルをフォルダに入れて実行してください。
:::

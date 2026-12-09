# 大学院入試・専門科目 理工系総合問題集（全20問 動作検証用フルサンプル）

本書は、大学院理学・工学研究科レベルの厳選20問を収録した検証用サンプル問題集です。すべての数式・行列・極限・積分・確率・最適化・コード・表の解答は数式処理系による検算を完了しています。

:::point 本サンプルで検証できる要素
* **問題集専用ブロック**：`:::problem` / `:::hint` / `:::answer` / `:::solution` / `:::theorem` / `:::point` / `:::column`
* **多様なLaTeX数式**：留数積分、ガンマ関数、偏微分方程式、行列指数関数、特異値分解、ヒルベルト空間、確率分布、ラグランジュ方程式、ディラック記法、KKT条件、離散フーリエ変換
* **Markdown要素**：複数行の `aligned` 数式、行列（`pmatrix` / `bmatrix`）、場合分け（`cases`）、表、箇条書き、引用、Pythonコードブロック、手動改ページ
:::

---

## 第1章　解析学・複素解析・微分方程式

:::theorem 留数定理（Cauchy's Residue Theorem）
単連結領域 $D$ 内の単純閉曲線 $C$（正の向き）の内部に有限個の孤立特異点 $z_1, \dots, z_m$ をもち、$f(z)$ がそれらを除いて正則であるとき、次が成り立つ。
$$\oint_C f(z)\,dz = 2\pi i \sum_{k=1}^{m} \operatorname{Res}(f, z_k)$$
:::

:::problem 問1（複素解析・留数定理による広義積分／難易度：★★☆）
次の広義積分の値を、複素積分と留数定理を用いて厳密に求めよ。
$$I = \int_{-\infty}^{\infty} \frac{dx}{(x^2 + 1)(x^2 + 4)}$$
:::

:::hint
被積分関数 $f(z) = \frac{1}{(z^2+1)(z^2+4)}$ を上半平面の半円弧 $C_R$ と実軸区間 $[-R, R]$ からなる閉曲線で積分する。上半平面にある1位の極は $z = i$ と $z = 2i$ の2点である。
:::

:::answer
$$I = \frac{\pi}{6}$$
:::

:::solution
複素関数 $f(z) = \frac{1}{(z^2+1)(z^2+4)}$ を考える。$f(z)$ の極は $z = \pm i, \pm 2i$ であり、すべて1位の極である。半径 $R > 2$ の上半平面の半円 $C_R : z = Re^{i\theta}$ ($0 \le \theta \le \pi$) と実軸区間 $[-R, R]$ からなる閉曲線 $\Gamma_R$ を正の向きにとると、内部に含まれる極は $z = i, 2i$ である。

各極における留数を計算する。
$$\begin{aligned}
\operatorname{Res}(f, i) &= \lim_{z \to i} (z - i)\frac{1}{(z-i)(z+i)(z^2+4)} \\
&= \frac{1}{(2i)(-1+4)} = \frac{1}{6i} = -\frac{i}{6}
\end{aligned}$$
$$\begin{aligned}
\operatorname{Res}(f, 2i) &= \lim_{z \to 2i} (z - 2i)\frac{1}{(z^2+1)(z-2i)(z+2i)} \\
&= \frac{1}{(-4+1)(4i)} = -\frac{1}{12i} = \frac{i}{12}
\end{aligned}$$

留数定理より、
$$\oint_{\Gamma_R} f(z)\,dz = 2\pi i \left(-\frac{i}{6} + \frac{i}{12}\right) = 2\pi i \left(-\frac{i}{12}\right) = \frac{\pi}{6}$$

一方、半円弧 $C_R$ 上では $|z| = R$ に対して三角不等式より $|z^2+1| \ge R^2 - 1$、$|z^2+4| \ge R^2 - 4$ であるから、
$$\left|\int_{C_R} f(z)\,dz\right| \le \frac{\pi R}{(R^2 - 1)(R^2 - 4)} \xrightarrow{R \to \infty} 0$$

よって $R \to \infty$ の極限をとることで $I = \frac{\pi}{6}$ を得る。
:::

:::problem 問2（特殊関数・ベータ関数とガンマ関数／難易度：★★☆）
次の広義積分の値を、ベータ関数 $B(p, q)$ とガンマ関数 $\Gamma(z)$ の関係を用いて求めよ。
$$J = \int_0^{\infty} \frac{\sqrt{x}}{(1 + x)^2}\,dx$$
:::

:::hint
ベータ関数の第2種積分表示
$$B(p, q) = \int_0^{\infty} \frac{x^{p-1}}{(1 + x)^{p+q}}\,dx = \frac{\Gamma(p)\Gamma(q)}{\Gamma(p+q)}$$
および $\Gamma\left(\frac{1}{2}\right) = \sqrt{\pi}$、$\Gamma(z+1) = z\Gamma(z)$ を用いる。
:::

:::answer
$$J = \frac{\pi}{2}$$
:::

:::solution
$x = \frac{t}{1 - t}$（$0 \le t < 1$）と変数変換すると、$dx = \frac{dt}{(1-t)^2}$、$1 + x = \frac{1}{1 - t}$ となる。これを $J$ に代入すると、
$$\begin{aligned}
J &= \int_0^1 \frac{t^{1/2}}{(1-t)^{1/2}} \cdot (1-t)^2 \cdot \frac{dt}{(1-t)^2} \\
&= \int_0^1 t^{1/2} (1 - t)^{-1/2}\,dt \\
&= \int_0^1 t^{3/2 - 1} (1 - t)^{1/2 - 1}\,dt = B\left(\frac{3}{2}, \frac{1}{2}\right)
\end{aligned}$$

ベータ関数とガンマ関数の関係式、および $\Gamma\left(\frac{3}{2}\right) = \frac{1}{2}\Gamma\left(\frac{1}{2}\right) = \frac{\sqrt{\pi}}{2}$、$\Gamma(2) = 1! = 1$ より、
$$J = \frac{\Gamma(3/2)\,\Gamma(1/2)}{\Gamma(2)} = \frac{(\sqrt{\pi}/2)\cdot \sqrt{\pi}}{1} = \frac{\pi}{2}$$
を得る。
:::

:::problem 問3（常微分方程式・初期値問題／難易度：★☆☆）
次の2階非斉次線形常微分方程式の初期値問題を解け。
$$y''(t) - 3y'(t) + 2y(t) = e^t, \qquad y(0) = 1, \quad y'(0) = 0$$
:::

:::hint
特性方程式 $\lambda^2 - 3\lambda + 2 = 0$ の解 $\lambda = 1$ が右辺 $e^t$ の指数と重複しているため、特殊解は $y_p(t) = A t e^t$ の形でおく（ラプラス変換で解いてもよい）。
:::

:::answer
$$y(t) = (1 - t)e^t$$
:::

:::solution
**方法1：未定係数法**

斉次方程式 $y'' - 3y' + 2y = 0$ の特性方程式は $\lambda^2 - 3\lambda + 2 = (\lambda - 1)(\lambda - 2) = 0$ より $\lambda = 1, 2$。したがって斉次一般解は $y_h(t) = C_1 e^t + C_2 e^{2t}$ である。

非斉次項 $e^t$ が特性根 $\lambda = 1$ と重複するため、特殊解を $y_p(t) = A t e^t$ とおく。
$$y_p'(t) = A(1+t)e^t, \qquad y_p''(t) = A(2+t)e^t$$
元の微分方程式に代入すると、
$$A\bigl[(2+t) - 3(1+t) + 2t\bigr]e^t = -A e^t = e^t$$
より $A = -1$ を得る。したがって一般解は
$$y(t) = C_1 e^t + C_2 e^{2t} - t e^t$$
である。初期条件を適用すると、
* $y(0) = C_1 + C_2 = 1$
* $y'(t) = (C_1 - 1)e^t + 2C_2 e^{2t} - t e^t$ より $y'(0) = C_1 + 2C_2 - 1 = 0$

連立方程式を解くと $C_2 = 0$、$C_1 = 1$ となる。よって求める解は $y(t) = (1 - t)e^t$ である。

**方法2：ラプラス変換による検算**

$Y(s) = \mathcal{L}[y(t)]$ とおくと、$(s^2 Y - s) - 3(sY - 1) + 2Y = \frac{1}{s-1}$ より、
$$(s-1)(s-2)Y(s) = s - 3 + \frac{1}{s-1} = \frac{(s-2)^2}{s-1}$$
ゆえに $Y(s) = \frac{s-2}{(s-1)^2} = \frac{1}{s-1} - \frac{1}{(s-1)^2}$。逆変換により $y(t) = e^t - te^t = (1-t)e^t$ が確認できる。
:::

:::problem 問4（偏微分方程式・1次元熱伝導方程式／難易度：★★★）
区間 $0 < x < \pi$、時刻 $t > 0$ における1次元熱伝導方程式の初期値・境界値問題を解け（$\kappa > 0$ は熱拡散率とする）。
$$\begin{cases}
\dfrac{\partial u}{\partial t} = \kappa \dfrac{\partial^2 u}{\partial x^2} & (0 < x < \pi,\; t > 0) \\[6pt]
u(0, t) = u(\pi, t) = 0 & (t > 0) \\[4pt]
u(x, 0) = x(\pi - x) & (0 \le x \le \pi)
\end{cases}$$
:::

:::hint
変数分離 $u(x, t) = X(x)T(t)$ により固有関数系 $\{\sin(nx)\}_{n=1}^{\infty}$ を得たのち、初期条件 $x(\pi - x)$ をフーリエ正弦級数展開する。部分積分を2回用いると偶数項が消える。
:::

:::answer
$$u(x, t) = \frac{8}{\pi} \sum_{m=0}^{\infty} \frac{1}{(2m+1)^3} e^{-\kappa (2m+1)^2 t} \sin\bigl((2m+1)x\bigr)$$
:::

:::solution
$u(x, t) = X(x)T(t)$ と変数分離して偏微分方程式に代入すると、分離定数 $-\lambda$ を用いて
$$\frac{T'(t)}{\kappa T(t)} = \frac{X''(x)}{X(x)} = -\lambda$$
となる。境界条件 $X(0) = X(\pi) = 0$ のもとで非自明解が存在するのは $\lambda = n^2$（$n = 1, 2, 3, \dots$）のときに限られ、対応する固有関数と時間因子は
$$X_n(x) = \sin(nx), \qquad T_n(t) = e^{-\kappa n^2 t}$$
である。重ね合わせの原理より一般解は
$$u(x, t) = \sum_{n=1}^{\infty} b_n e^{-\kappa n^2 t} \sin(nx)$$
と表される。初期条件 $u(x, 0) = x(\pi - x)$ より、フーリエ正弦係数 $b_n$ は
$$b_n = \frac{2}{\pi} \int_0^{\pi} x(\pi - x)\sin(nx)\,dx$$
である。部分積分を順に適用する。
$$\begin{aligned}
\int_0^{\pi} x(\pi - x)\sin(nx)\,dx &= \left[-x(\pi - x)\frac{\cos(nx)}{n}\right]_0^{\pi} + \frac{1}{n}\int_0^{\pi} (\pi - 2x)\cos(nx)\,dx \\
&= 0 + \left[(\pi - 2x)\frac{\sin(nx)}{n^2}\right]_0^{\pi} + \frac{2}{n^2}\int_0^{\pi} \sin(nx)\,dx \\
&= \frac{2}{n^3}\bigl[-\cos(nx)\bigr]_0^{\pi} = \frac{2\bigl(1 - (-1)^n\bigr)}{n^3}
\end{aligned}$$

したがって、
$$b_n = \frac{4\bigl(1 - (-1)^n\bigr)}{\pi n^3} = \begin{cases}
\dfrac{8}{\pi n^3} & (n = 1, 3, 5, \dots) \\[6pt]
0 & (n = 2, 4, 6, \dots)
\end{cases}$$

$n = 2m + 1$（$m = 0, 1, 2, \dots$）とおき直して代入すれば、求める解を得る。
:::

---

## 第2章　線形代数・関数解析・行列論

:::problem 問5（ジョルダン標準形と行列指数関数／難易度：★★★）
次の $3 \times 3$ 行列 $A$ のジョルダン標準形 $J$ および正則行列 $P$（$P^{-1}AP = J$）を求め、それを用いて行列指数関数 $e^{tA}$ を計算せよ。
$$A = \begin{pmatrix} 2 & 0 & 1 \\ 0 & 2 & 1 \\ 1 & -1 & 3 \end{pmatrix}$$
:::

:::hint
固有多項式 $\det(\lambda I - A) = (\lambda - 2)^2(\lambda - 3)$ に対し、$\dim\ker(A - 2I) = 1$ である。固有ベクトル $\mathbf{v}_1$ と広義固有ベクトル $(A - 2I)\mathbf{v}_2 = \mathbf{v}_1$ を構成し、$e^{tA} = P e^{tJ} P^{-1}$ を計算する。
:::

:::answer
$$J = \begin{pmatrix} 2 & 1 & 0 \\ 0 & 2 & 0 \\ 0 & 0 & 3 \end{pmatrix}, \qquad P = \begin{pmatrix} 1 & 0 & 1 \\ 1 & 1 & 1 \\ 0 & 1 & 1 \end{pmatrix}$$
$$e^{tA} = \begin{pmatrix}
e^{3t} - t e^{2t} & (1+t)e^{2t} - e^{3t} & e^{3t} - e^{2t} \\
e^{3t} - (1+t)e^{2t} & (2+t)e^{2t} - e^{3t} & e^{3t} - e^{2t} \\
e^{3t} - e^{2t} & e^{2t} - e^{3t} & e^{3t}
\end{pmatrix}$$
:::

:::solution
**1. 固有多項式と固有値**
$$\begin{aligned}
\det(\lambda I - A) &= \det\begin{pmatrix} \lambda - 2 & 0 & -1 \\ 0 & \lambda - 2 & -1 \\ -1 & 1 & \lambda - 3 \end{pmatrix} \\
&= (\lambda - 2)\bigl[(\lambda - 2)(\lambda - 3) + 1\bigr] - 1\cdot(\lambda - 2) \\
&= (\lambda - 2)(\lambda^2 - 5\lambda + 6) = (\lambda - 2)^2(\lambda - 3)
\end{aligned}$$
よって固有値は $\lambda = 2$（重複度2）と $\lambda = 3$（重複度1）である。

**2. 固有ベクトルと広義固有ベクトル**

* $\lambda = 2$ に対して、
  $$A - 2I = \begin{pmatrix} 0 & 0 & 1 \\ 0 & 0 & 1 \\ 1 & -1 & 1 \end{pmatrix}$$
  $\operatorname{rank}(A - 2I) = 2$ より固有空間は1次元で、基底として $\mathbf{v}_1 = (1, 1, 0)^T$ がとれる。次に $(A - 2I)\mathbf{v}_2 = \mathbf{v}_1$ を解くと、$z = 1$、$x - y + z = 0$ より特解として $\mathbf{v}_2 = (0, 1, 1)^T$ を得る。
* $\lambda = 3$ に対して、
  $$A - 3I = \begin{pmatrix} -1 & 0 & 1 \\ 0 & -1 & 1 \\ 1 & -1 & 0 \end{pmatrix}$$
  より固有ベクトルとして $\mathbf{v}_3 = (1, 1, 1)^T$ を得る。

**3. 変換行列とその逆行列**

$P = (\mathbf{v}_1, \mathbf{v}_2, \mathbf{v}_3) = \begin{pmatrix} 1 & 0 & 1 \\ 1 & 1 & 1 \\ 0 & 1 & 1 \end{pmatrix}$ とおくと $\det P = 1$ であり、逆行列は
$$P^{-1} = \begin{pmatrix} 0 & 1 & -1 \\ -1 & 1 & 0 \\ 1 & -1 & 1 \end{pmatrix}$$
となる。

**4. 行列指数関数の計算**

$J = \operatorname{diag}(J_2(2), 3)$ に対し、
$$e^{tJ} = \begin{pmatrix} e^{2t} & t e^{2t} & 0 \\ 0 & e^{2t} & 0 \\ 0 & 0 & e^{3t} \end{pmatrix}$$
であるから、$e^{tA} = P e^{tJ} P^{-1}$ を計算すると、
$$\begin{aligned}
P e^{tJ} &= \begin{pmatrix} e^{2t} & t e^{2t} & e^{3t} \\ e^{2t} & (1+t)e^{2t} & e^{3t} \\ 0 & e^{2t} & e^{3t} \end{pmatrix}
\end{aligned}$$
これに右から $P^{-1}$ を掛ければ、解答の $e^{tA}$ を得る（$t=0$ で $I$ に一致し、$\frac{d}{dt}e^{tA} = A e^{tA}$ を満たす）。
:::

:::problem 問6（特異値分解とムーア＝ペンローズ擬似逆行列／難易度：★★★）
次の $2 \times 3$ 行列 $A$ の特異値分解 $A = U \Sigma V^T$ を求めよ。さらに、ムーア＝ペンローズ擬似逆行列 $A^+$ を用いて、劣決定連立一次方程式 $A\mathbf{x} = \begin{pmatrix} 1 \\ 2 \end{pmatrix}$ の最小ノルム解 $\hat{\mathbf{x}}$ を求めよ。
$$A = \begin{pmatrix} 3 & 2 & 2 \\ 2 & 3 & -2 \end{pmatrix}$$
:::

:::hint
$A A^T$ は $2 \times 2$ 対称行列となるため、まず $A A^T$ の固有値と正規直交固有ベクトル $\mathbf{u}_1, \mathbf{u}_2$ を求めるのが最も速い。次に $\mathbf{v}_i = \frac{1}{\sigma_i} A^T \mathbf{u}_i$ で右特異ベクトルを求め、3本目の $\mathbf{v}_3$ は直交補空間から選ぶ。
:::

:::answer
$$\Sigma = \begin{pmatrix} 5 & 0 & 0 \\ 0 & 3 & 0 \end{pmatrix}, \qquad U = \frac{1}{\sqrt{2}}\begin{pmatrix} 1 & 1 \\ 1 & -1 \end{pmatrix}$$
$$V = \begin{pmatrix} 1/\sqrt{2} & 1/(3\sqrt{2}) & 2/3 \\ 1/\sqrt{2} & -1/(3\sqrt{2}) & -2/3 \\ 0 & 4/(3\sqrt{2}) & -1/3 \end{pmatrix}$$
$$A^+ = \frac{1}{45}\begin{pmatrix} 7 & 2 \\ 2 & 7 \\ 10 & -10 \end{pmatrix}, \qquad \hat{\mathbf{x}} = \begin{pmatrix} 11/45 \\ 16/45 \\ -2/9 \end{pmatrix}$$
:::

:::solution
**1. $A A^T$ の固有値分解と左特異ベクトル**
$$A A^T = \begin{pmatrix} 17 & 8 \\ 8 & 17 \end{pmatrix}$$
固有方程式は $(17 - \lambda)^2 - 64 = (\lambda - 25)(\lambda - 9) = 0$ より、固有値は $\lambda_1 = 25, \lambda_2 = 9$。よって特異値は $\sigma_1 = 5, \sigma_2 = 3$ であり、対応する正規直交固有ベクトルは
$$\mathbf{u}_1 = \frac{1}{\sqrt{2}}\begin{pmatrix} 1 \\ 1 \end{pmatrix}, \qquad \mathbf{u}_2 = \frac{1}{\sqrt{2}}\begin{pmatrix} 1 \\ -1 \end{pmatrix}$$

**2. 右特異ベクトル $V$ の構成**
$$\mathbf{v}_1 = \frac{1}{5}A^T \mathbf{u}_1 = \frac{1}{5\sqrt{2}}\begin{pmatrix} 5 \\ 5 \\ 0 \end{pmatrix} = \frac{1}{\sqrt{2}}\begin{pmatrix} 1 \\ 1 \\ 0 \end{pmatrix}$$
$$\mathbf{v}_2 = \frac{1}{3}A^T \mathbf{u}_2 = \frac{1}{3\sqrt{2}}\begin{pmatrix} 1 \\ -1 \\ 4 \end{pmatrix}$$
$\mathbf{v}_1, \mathbf{v}_2$ の双方に直交する単位ベクトル $\mathbf{v}_3$ を求めると、$x + y = 0$ かつ $x - y + 4z = 0$ より $x = -2z, y = 2z$ となるため、正規化して
$$\mathbf{v}_3 = \frac{1}{3}\begin{pmatrix} 2 \\ -2 \\ -1 \end{pmatrix}$$
を得る（実際 $U \Sigma V^T = A$ が成立する）。

**3. 擬似逆行列 $A^+$ と最小ノルム解**

$\Sigma^+ = \begin{pmatrix} 1/5 & 0 \\ 0 & 1/3 \\ 0 & 0 \end{pmatrix}$ より $A^+ = V \Sigma^+ U^T = \frac{1}{5}\mathbf{v}_1 \mathbf{u}_1^T + \frac{1}{3}\mathbf{v}_2 \mathbf{u}_2^T$ を計算する。
$$\begin{aligned}
A^+ &= \frac{1}{10}\begin{pmatrix} 1 & 1 \\ 1 & 1 \\ 0 & 0 \end{pmatrix} + \frac{1}{18}\begin{pmatrix} 1 & -1 \\ -1 & 1 \\ 4 & -4 \end{pmatrix} \\
&= \frac{1}{90}\begin{pmatrix} 14 & 4 \\ 4 & 14 \\ 20 & -20 \end{pmatrix} = \frac{1}{45}\begin{pmatrix} 7 & 2 \\ 2 & 7 \\ 10 & -10 \end{pmatrix}
\end{aligned}$$
よって $\mathbf{b} = (1, 2)^T$ に対する最小ノルム解は
$$\hat{\mathbf{x}} = A^+ \mathbf{b} = \frac{1}{45}\begin{pmatrix} 7 + 4 \\ 2 + 14 \\ 10 - 20 \end{pmatrix} = \begin{pmatrix} 11/45 \\ 16/45 \\ -10/45 \end{pmatrix} = \begin{pmatrix} 11/45 \\ 16/45 \\ -2/9 \end{pmatrix}$$
である。
:::

:::problem 問7（ヒルベルト空間 $L^2([-1,1])$ における最良近似／難易度：★★☆）
内積 $\langle f, g \rangle = \int_{-1}^{1} f(x)g(x)\,dx$ を備えたヒルベルト空間 $L^2([-1, 1])$ において、関数 $f(x) = |x|$ に対する2次以下の多項式空間 $\mathcal{P}_2 = \operatorname{span}\{1, x, x^2\}$ 内の最良近似多項式 $p^*(x)$ と、その最小二乗誤差 $\|f - p^*\|_{L^2}^2$ を求めよ。
:::

:::hint
$\mathcal{P}_2$ の直交基底としてルジャンドル多項式 $P_0(x) = 1$、$P_1(x) = x$、$P_2(x) = \frac{1}{2}(3x^2 - 1)$ を用いると、直交射影公式
$$p^*(x) = \sum_{k=0}^{2} \frac{\langle f, P_k \rangle}{\langle P_k, P_k \rangle} P_k(x)$$
で直ちに求まる。
:::

:::answer
$$p^*(x) = \frac{15}{16}x^2 + \frac{3}{16}, \qquad \|f - p^*\|_{L^2}^2 = \frac{1}{96}$$
:::

:::solution
ルジャンドル多項式 $P_0(x) = 1$、$P_1(x) = x$、$P_2(x) = \frac{1}{2}(3x^2 - 1)$ は $L^2([-1, 1])$ において互いに直交し、ノルムの2乗は $\langle P_k, P_k \rangle = \frac{2}{2k+1}$、すなわち
$$\langle P_0, P_0 \rangle = 2, \qquad \langle P_1, P_1 \rangle = \frac{2}{3}, \qquad \langle P_2, P_2 \rangle = \frac{2}{5}$$
である。$f(x) = |x|$ は偶関数なので、奇関数との内積は $0$ となる。
$$\langle f, P_0 \rangle = 2\int_0^1 x\,dx = 1, \qquad \langle f, P_1 \rangle = 0$$
$$\langle f, P_2 \rangle = 2\int_0^1 x \cdot \frac{3x^2 - 1}{2}\,dx = \int_0^1 (3x^3 - x)\,dx = \frac{3}{4} - \frac{1}{2} = \frac{1}{4}$$

したがって各展開係数は
$$c_0 = \frac{1}{2}, \qquad c_1 = 0, \qquad c_2 = \frac{1/4}{2/5} = \frac{5}{8}$$
となり、最良近似多項式は
$$p^*(x) = \frac{1}{2} \cdot 1 + \frac{5}{8} \cdot \frac{3x^2 - 1}{2} = \frac{15}{16}x^2 + \frac{3}{16}$$
である。さらにピタゴラスの定理（直交分解）と $\|f\|_{L^2}^2 = \int_{-1}^1 x^2\,dx = \frac{2}{3}$ より、最小二乗誤差は
$$\begin{aligned}
\|f - p^*\|_{L^2}^2 &= \|f\|_{L^2}^2 - \sum_{k=0}^{2} c_k^2 \|P_k\|_{L^2}^2 \\
&= \frac{2}{3} - \left(\frac{1}{4}\cdot 2 + \frac{25}{64}\cdot \frac{2}{5}\right) \\
&= \frac{2}{3} - \frac{1}{2} - \frac{5}{32} = \frac{64 - 48 - 15}{96} = \frac{1}{96}
\end{aligned}$$
となる。
:::

:::problem 問8（対称行列のスペクトル分解とレイリー商／難易度：★★☆）
次の実対称行列 $A$ について、
$$A = \begin{pmatrix} 3 & -1 & 0 \\ -1 & 2 & -1 \\ 0 & -1 & 3 \end{pmatrix}$$
1. 固有値と正規直交固有ベクトルを求め、スペクトル分解 $A = \sum_{i=1}^3 \lambda_i \mathbf{q}_i \mathbf{q}_i^T$ を書き下せ。
2. 任意の非零ベクトル $\mathbf{x} \in \mathbb{R}^3$ に対するレイリー商 $R(\mathbf{x}) = \frac{\mathbf{x}^T A \mathbf{x}}{\mathbf{x}^T \mathbf{x}}$ の最大値と最小値、およびそれらを達成する単位ベクトルを求めよ。
:::

:::hint
$A$ の対称性（1行目と3行目が対称）に注目すると、$(-1, 0, 1)^T$ が直ちに固有ベクトルであることが分かる。レイリー商の最大・最小値はそれぞれ最大・最小固有値に等しい。
:::

:::answer
1. 固有値 $\lambda_1 = 1, \lambda_2 = 3, \lambda_3 = 4$、正規直交固有ベクトル
   $$\mathbf{q}_1 = \frac{1}{\sqrt{6}}\begin{pmatrix} 1 \\ 2 \\ 1 \end{pmatrix}, \quad \mathbf{q}_2 = \frac{1}{\sqrt{2}}\begin{pmatrix} -1 \\ 0 \\ 1 \end{pmatrix}, \quad \mathbf{q}_3 = \frac{1}{\sqrt{3}}\begin{pmatrix} 1 \\ -1 \\ 1 \end{pmatrix}$$
2. 最大値 $4$（$\pm\mathbf{q}_3$ で達成）、最小値 $1$（$\pm\mathbf{q}_1$ で達成）
:::

:::solution
**1. 固有値と正規直交基底**

固有多項式を展開する。
$$\begin{aligned}
\det(\lambda I - A) &= \det\begin{pmatrix} \lambda - 3 & 1 & 0 \\ 1 & \lambda - 2 & 1 \\ 0 & 1 & \lambda - 3 \end{pmatrix} \\
&= (\lambda - 3)\bigl[(\lambda - 2)(\lambda - 3) - 1\bigr] - (\lambda - 3) \\
&= (\lambda - 3)(\lambda^2 - 5\lambda + 4) = (\lambda - 1)(\lambda - 3)(\lambda - 4)
\end{aligned}$$
よって固有値は $\lambda_1 = 1, \lambda_2 = 3, \lambda_3 = 4$ である。各固有ベクトルを求めて正規化すると、
* $\lambda_1 = 1$：$(A - I)\mathbf{v} = \mathbf{0} \implies \mathbf{v} \propto (1, 2, 1)^T$、ゆえに $\mathbf{q}_1 = \frac{1}{\sqrt{6}}(1, 2, 1)^T$
* $\lambda_2 = 3$：$(A - 3I)\mathbf{v} = \mathbf{0} \implies \mathbf{v} \propto (-1, 0, 1)^T$、ゆえに $\mathbf{q}_2 = \frac{1}{\sqrt{2}}(-1, 0, 1)^T$
* $\lambda_3 = 4$：$(A - 4I)\mathbf{v} = \mathbf{0} \implies \mathbf{v} \propto (1, -1, 1)^T$、ゆえに $\mathbf{q}_3 = \frac{1}{\sqrt{3}}(1, -1, 1)^T$

異なる固有値に属する実対称行列の固有ベクトルは互いに直交するため、$A = \mathbf{q}_1\mathbf{q}_1^T + 3\mathbf{q}_2\mathbf{q}_2^T + 4\mathbf{q}_3\mathbf{q}_3^T$ とスペクトル分解される。

**2. レイリー商の最大・最小値**

任意の $\mathbf{x} \neq \mathbf{0}$ を $\mathbf{x} = c_1\mathbf{q}_1 + c_2\mathbf{q}_2 + c_3\mathbf{q}_3$ と展開すると、
$$R(\mathbf{x}) = \frac{c_1^2 + 3c_2^2 + 4c_3^2}{c_1^2 + c_2^2 + c_3^2}$$
よって $1 \le R(\mathbf{x}) \le 4$ が成り立ち、最小値 $1$ は $c_2 = c_3 = 0$（すなわち $\mathbf{x} = \pm\mathbf{q}_1$）、最大値 $4$ は $c_1 = c_2 = 0$（すなわち $\mathbf{x} = \pm\mathbf{q}_3$）で達成される。
:::

---

## 第3章　確率論・数理統計・情報理論

:::problem 問9（ガンマ分布のモーメント母関数と再生性／難易度：★★☆）
確率変数 $X$ が形状母数 $\alpha > 0$、尺度（レート）母数 $\beta > 0$ のガンマ分布 $\operatorname{Gamma}(\alpha, \beta)$ に従うとする。確率密度関数は
$$f(x) = \frac{\beta^\alpha}{\Gamma(\alpha)} x^{\alpha - 1} e^{-\beta x} \qquad (x > 0)$$
である。
1. モーメント母関数 $M_X(s) = E[e^{sX}]$（$s < \beta$）を求め、これを用いて平均 $E[X]$ と分散 $\operatorname{Var}(X)$ を導出せよ。
2. $X_1 \sim \operatorname{Gamma}(\alpha_1, \beta)$ と $X_2 \sim \operatorname{Gamma}(\alpha_2, \beta)$ が互いに独立であるとき、和 $Y = X_1 + X_2$ の従う分布を示せ。
:::

:::hint
$M_X(s)$ の積分では被積分関数の指数部分を $-(\beta - s)x$ にまとめ、ガンマ分布の規格化条件 $\int_0^\infty x^{\alpha-1}e^{-cx}\,dx = \frac{\Gamma(\alpha)}{c^\alpha}$ を利用する。
:::

:::answer
1. $M_X(s) = \left(1 - \dfrac{s}{\beta}\right)^{-\alpha}$（$s < \beta$）、$E[X] = \dfrac{\alpha}{\beta}$、$\operatorname{Var}(X) = \dfrac{\alpha}{\beta^2}$
2. $Y = X_1 + X_2 \sim \operatorname{Gamma}(\alpha_1 + \alpha_2, \beta)$
:::

:::solution
**1. モーメント母関数・平均・分散**

$s < \beta$ に対して $\beta - s > 0$ であるから、$u = (\beta - s)x$ とおくと、
$$\begin{aligned}
M_X(s) &= \int_0^\infty e^{sx} \frac{\beta^\alpha}{\Gamma(\alpha)} x^{\alpha - 1} e^{-\beta x}\,dx \\
&= \frac{\beta^\alpha}{\Gamma(\alpha)} \int_0^\infty x^{\alpha - 1} e^{-(\beta - s)x}\,dx \\
&= \frac{\beta^\alpha}{\Gamma(\alpha)} \cdot \frac{\Gamma(\alpha)}{(\beta - s)^\alpha} = \left(1 - \frac{s}{\beta}\right)^{-\alpha}
\end{aligned}$$
キュムラント母関数 $K_X(s) = \ln M_X(s) = -\alpha \ln\left(1 - \frac{s}{\beta}\right)$ を $s$ で微分して $s = 0$ を代入すると、
$$E[X] = K_X'(0) = \left.\frac{\alpha/\beta}{1 - s/\beta}\right|_{s=0} = \frac{\alpha}{\beta}$$
$$\operatorname{Var}(X) = K_X''(0) = \left.\frac{\alpha/\beta^2}{(1 - s/\beta)^2}\right|_{s=0} = \frac{\alpha}{\beta^2}$$

**2. 独立和の分布（再生性）**

$X_1, X_2$ は独立なので、$s < \beta$ に対して
$$M_{X_1 + X_2}(s) = M_{X_1}(s) M_{X_2}(s) = \left(1 - \frac{s}{\beta}\right)^{-\alpha_1} \left(1 - \frac{s}{\beta}\right)^{-\alpha_2} = \left(1 - \frac{s}{\beta}\right)^{-(\alpha_1 + \alpha_2)}$$
モーメント母関数の一意性より、$Y = X_1 + X_2 \sim \operatorname{Gamma}(\alpha_1 + \alpha_2, \beta)$ である。
:::

:::problem 問10（フィッシャー情報量・クラメール＝ラオの下限・UMVUE／難易度：★★★）
$X_1, \dots, X_n$ が平均 $\theta > 0$ の指数分布（確率密度関数 $f(x; \theta) = \frac{1}{\theta}e^{-x/\theta},\; x > 0$）からの独立標本であるとする。
1. 標本サイズ $n$ のフィッシャー情報量 $I_n(\theta)$ を求め、標本平均 $\bar{X}$ が $\theta$ の有効推定量であることを示せ。
2. $g(\theta) = \theta^2$ に対する一様最小分散不偏推定量（UMVUE）$T$ を求め、その分散 $\operatorname{Var}(T)$ がクラメール＝ラオの下限（CRLB）を厳密に上回ることを示せ。
:::

:::hint
問9の再生性より $S = \sum_{i=1}^n X_i \sim \operatorname{Gamma}(n, 1/\theta)$ である。$S$ は $\theta$ の完備十分統計量なので、レーマン＝シェッフェの定理より $S$ の関数で $\theta^2$ の不偏推定量となるものが UMVUE になる。
:::

:::answer
1. $I_n(\theta) = \dfrac{n}{\theta^2}$。$\operatorname{Var}(\bar{X}) = \dfrac{\theta^2}{n} = \dfrac{1}{I_n(\theta)}$ より有効推定量。
2. $T = \dfrac{S^2}{n(n+1)} = \dfrac{n}{n+1}\bar{X}^2$。分散は
   $$\operatorname{Var}(T) = \frac{2(2n+3)}{n(n+1)}\theta^4 > \frac{4\theta^4}{n} = \mathrm{CRLB}(\theta^2)$$
   （差は $\dfrac{2\theta^4}{n(n+1)} > 0$）。
:::

:::solution
**1. フィッシャー情報量と有効性**

1標本あたりの対数尤度は $\ell_1(\theta; x) = -\ln\theta - \frac{x}{\theta}$ である。2階微分は
$$\frac{\partial \ell_1}{\partial \theta} = -\frac{1}{\theta} + \frac{x}{\theta^2}, \qquad \frac{\partial^2 \ell_1}{\partial \theta^2} = \frac{1}{\theta^2} - \frac{2x}{\theta^3}$$
$E[X] = \theta$ より、1標本あたりのフィッシャー情報量は
$$I_1(\theta) = -E\left[\frac{\partial^2 \ell_1}{\partial \theta^2}\right] = -\left(\frac{1}{\theta^2} - \frac{2\theta}{\theta^3}\right) = \frac{1}{\theta^2}$$
独立性より $I_n(\theta) = n I_1(\theta) = \frac{n}{\theta^2}$。一方、$\operatorname{Var}(X_i) = \theta^2$ より $E[\bar{X}] = \theta$、$\operatorname{Var}(\bar{X}) = \frac{\theta^2}{n} = \frac{1}{I_n(\theta)}$ となり、クラメール＝ラオの下限を達成するため $\bar{X}$ は有効推定量である。

**2. $\theta^2$ の UMVUE と CRLB の比較**

$S = \sum_{i=1}^n X_i$ は指数型分布族の自然統計量であり、完備十分統計量である。また $S \sim \operatorname{Gamma}(n, 1/\theta)$ より、$k$ 次モーメントは
$$E[S^k] = \frac{\Gamma(n+k)}{\Gamma(n)}\theta^k$$
となる。特に $E[S^2] = n(n+1)\theta^2$ であるから、$T = \frac{S^2}{n(n+1)}$ は $E[T] = \theta^2$ を満たす。レーマン＝シェッフェの定理より、この $T$ が $\theta^2$ の一意な UMVUE である。

$E[S^4] = n(n+1)(n+2)(n+3)\theta^4$ を用いて分散を計算すると、
$$\begin{aligned}
\operatorname{Var}(T) &= \frac{E[S^4] - (E[S^2])^2}{n^2(n+1)^2} \\
&= \frac{n(n+1)(n+2)(n+3) - n^2(n+1)^2}{n^2(n+1)^2}\,\theta^4 \\
&= \frac{(n+2)(n+3) - n(n+1)}{n(n+1)}\,\theta^4 = \frac{2(2n+3)}{n(n+1)}\theta^4
\end{aligned}$$
一方、$g(\theta) = \theta^2$ のクラメール＝ラオの下限は
$$\mathrm{CRLB}(\theta^2) = \frac{(g'(\theta))^2}{I_n(\theta)} = \frac{4\theta^2}{n/\theta^2} = \frac{4\theta^4}{n}$$
両者の差は
$$\operatorname{Var}(T) - \mathrm{CRLB}(\theta^2) = \left(\frac{4n+6}{n(n+1)} - \frac{4n+4}{n(n+1)}\right)\theta^4 = \frac{2\theta^4}{n(n+1)} > 0$$
となり、UMVUE であっても CRLB を達成しない代表例となっている。
:::

:::problem 問11（マルコフ連鎖の定常分布と $k$ ステップ遷移確率／難易度：★★☆）
状態空間 $\{1, 2, 3\}$ 上の離散時間マルコフ連鎖の遷移確率行列が次で与えられている。
$$P = \begin{pmatrix}
1/2 & 1/2 & 0 \\
1/4 & 1/2 & 1/4 \\
0 & 1/2 & 1/2
\end{pmatrix}$$
1. 定常分布 $\boldsymbol{\pi} = (\pi_1, \pi_2, \pi_3)$ を求めよ。
2. 任意の正の整数 $k \ge 1$ に対する $k$ ステップ遷移確率行列 $P^k$ を閉じた式で表し、$\lim_{k \to \infty} P^k$ を求めよ。
:::

:::hint
$P$ の固有値は $\lambda = 1, \frac{1}{2}, 0$ であり、対角化可能である。さらに $P$ の対称性から、1行目と3行目の和・差のベクトルがそのまま右固有ベクトルになる。
:::

:::answer
1. $\boldsymbol{\pi} = \left(\dfrac{1}{4},\; \dfrac{1}{2},\; \dfrac{1}{4}\right)$
2. 任意の $k \ge 1$ に対して、
   $$P^k = \begin{pmatrix}
   \frac{1}{4} + \frac{1}{2^{k+1}} & \frac{1}{2} & \frac{1}{4} - \frac{1}{2^{k+1}} \\[4pt]
   \frac{1}{4} & \frac{1}{2} & \frac{1}{4} \\[4pt]
   \frac{1}{4} - \frac{1}{2^{k+1}} & \frac{1}{2} & \frac{1}{4} + \frac{1}{2^{k+1}}
   \end{pmatrix}, \qquad \lim_{k \to \infty} P^k = \begin{pmatrix}
   1/4 & 1/2 & 1/4 \\
   1/4 & 1/2 & 1/4 \\
   1/4 & 1/2 & 1/4
   \end{pmatrix}$$
:::

:::solution
**1. 定常分布**

$\boldsymbol{\pi} P = \boldsymbol{\pi}$ より、
$$\frac{1}{2}\pi_1 + \frac{1}{4}\pi_2 = \pi_1, \qquad \frac{1}{2}\pi_1 + \frac{1}{2}\pi_2 + \frac{1}{2}\pi_3 = \pi_2, \qquad \frac{1}{4}\pi_2 + \frac{1}{2}\pi_3 = \pi_3$$
第1式と第3式より $\pi_1 = \pi_3 = \frac{1}{2}\pi_2$。規格化条件 $\pi_1 + \pi_2 + \pi_3 = 1$ より $2\pi_2 = 1$ となるため、$\boldsymbol{\pi} = \left(\frac{1}{4}, \frac{1}{2}, \frac{1}{4}\right)$ を得る。

**2. $P^k$ の閉形式**

確率行列なので $\lambda_1 = 1$（右固有ベクトル $\mathbf{r}_1 = (1, 1, 1)^T$、左固有ベクトル $\mathbf{l}_1^T = \boldsymbol{\pi}$）をもつ。さらに、
* $\mathbf{r}_2 = (1, 0, -1)^T$ に対して $P\mathbf{r}_2 = \frac{1}{2}\mathbf{r}_2$ より $\lambda_2 = \frac{1}{2}$。
* トレース $\operatorname{tr}(P) = \frac{3}{2} = \lambda_1 + \lambda_2 + \lambda_3$ より $\lambda_3 = 0$。

スペクトル展開において $\lambda_3 = 0$ の項は $k \ge 1$ で完全に消えるため、$P^k = \mathbf{r}_1 \mathbf{l}_1^T + \left(\frac{1}{2}\right)^k \mathbf{r}_2 \mathbf{l}_2^T$ と書ける。$\mathbf{l}_2^T P = \frac{1}{2}\mathbf{l}_2^T$ かつ $\mathbf{l}_2^T \mathbf{r}_2 = 1$ を満たす左固有ベクトルは $\mathbf{l}_2^T = \left(\frac{1}{2}, 0, -\frac{1}{2}\right)$ である。よって $k \ge 1$ に対して
$$P^k = \begin{pmatrix} 1/4 & 1/2 & 1/4 \\ 1/4 & 1/2 & 1/4 \\ 1/4 & 1/2 & 1/4 \end{pmatrix} + \frac{1}{2^{k+1}}\begin{pmatrix} 1 & 0 & -1 \\ 0 & 0 & 0 \\ -1 & 0 & 1 \end{pmatrix}$$
を得る。$k \to \infty$ で第2項は $0$ に収束し、すべての行が定常分布 $\boldsymbol{\pi}$ に一致する。
:::

:::problem 問12（情報理論・通信路容量とKLダイバージェンス／難易度：★★☆）
1. 反転確率 $p = \frac{1}{4}$ の二元対称通信路（BSC）について、通信路容量 $C$（単位：bit）を $\log_2 3$ を用いて表せ。
2. 二つのベルヌーイ分布 $P = \operatorname{Bern}\left(\frac{1}{2}\right)$ と $Q = \operatorname{Bern}\left(\frac{1}{4}\right)$ の間のカルバック・ライブラー（KL）ダイバージェンス $D_{\mathrm{KL}}(P \| Q)$（底は2）を求めよ。
:::

:::hint
BSC の容量は $C = \max_{p(x)} I(X; Y) = 1 - H_2(p)$ で与えられ、一様入力分布 $P(X=0)=P(X=1)=\frac{1}{2}$ で達成される。ここで $H_2(p) = -p\log_2 p - (1-p)\log_2(1-p)$ は二値エントロピー関数である。
:::

:::answer
1. $C = \dfrac{3}{4}\log_2 3 - 1 \approx 0.1887\;\text{bit}$
2. $D_{\mathrm{KL}}(P \| Q) = 1 - \dfrac{1}{2}\log_2 3 \approx 0.2075\;\text{bit}$
:::

:::solution
**1. BSC の通信路容量**

相互情報量は $I(X; Y) = H(Y) - H(Y|X)$ である。BSC では入力 $x \in \{0, 1\}$ によらず条件付きエントロピーが $H(Y|X=x) = H_2(p)$ で一定であるため、$H(Y|X) = H_2(p)$ となる。また出力 $Y$ は2値確率変数なので $H(Y) \le 1$ であり、等号は $P(X=0)=P(X=1)=\frac{1}{2}$ のとき達成される。

$p = \frac{1}{4}$ を代入すると、
$$\begin{aligned}
H_2\left(\frac{1}{4}\right) &= -\frac{1}{4}\log_2\frac{1}{4} - \frac{3}{4}\log_2\frac{3}{4} \\
&= -\frac{1}{4}(-2) - \frac{3}{4}(\log_2 3 - 2) = 2 - \frac{3}{4}\log_2 3
\end{aligned}$$
したがって通信路容量は
$$C = 1 - H_2\left(\frac{1}{4}\right) = \frac{3}{4}\log_2 3 - 1 \approx 0.1887\;\text{bit}$$

**2. KL ダイバージェンス**

定義 $D_{\mathrm{KL}}(P \| Q) = \sum_{x \in \{0,1\}} P(x)\log_2\frac{P(x)}{Q(x)}$ より、
$$\begin{aligned}
D_{\mathrm{KL}}(P \| Q) &= \frac{1}{2}\log_2\frac{1/2}{1/4} + \frac{1}{2}\log_2\frac{1/2}{3/4} \\
&= \frac{1}{2}\log_2 2 + \frac{1}{2}\log_2\frac{2}{3} = 1 - \frac{1}{2}\log_2 3 \approx 0.2075\;\text{bit}
\end{aligned}$$
（ギブスの不等式より $D_{\mathrm{KL}}(P \| Q) > 0$ を満たしている）。
:::

---

## 第4章　理論物理学（解析力学・量子力学・統計力学・電磁気学）

:::problem 問13（解析力学・動く斜面上の質点／難易度：★★☆）
滑らかな水平面上に、質量 $M$・仰角 $\theta$ の直角三角形の斜面台が置かれている。この滑らかな斜面の上を質量 $m$ の質点が重力加速度 $g$ のもとで滑り落ちるとき、斜面台の水平座標を $X(t)$、斜面に沿った下向きの質点の相対位置を $s(t)$ として、ラグランジュ方程式から加速度 $\ddot{X}$ および $\ddot{s}$ を求めよ。
:::

:::hint
質点の静止座標は $x_m = X + s\cos\theta$、$y_m = -s\sin\theta$ となる。座標 $X$ は循環座標（ラグランジアンに陽に含まれない）なので、水平方向の一般化運動量が保存される。
:::

:::answer
$$\ddot{X} = -\frac{m g \sin\theta \cos\theta}{M + m\sin^2\theta}, \qquad \ddot{s} = \frac{(M + m)g\sin\theta}{M + m\sin^2\theta}$$
:::

:::solution
質点の静止系での速度成分は $\dot{x}_m = \dot{X} + \dot{s}\cos\theta$、$\dot{y}_m = -\dot{s}\sin\theta$ であるから、系全体の運動エネルギー $T$ とポテンシャルエネルギー $V$ は
$$T = \frac{1}{2}M\dot{X}^2 + \frac{1}{2}m\left(\dot{X}^2 + 2\dot{X}\dot{s}\cos\theta + \dot{s}^2\right), \qquad V = -mgs\sin\theta$$
したがってラグランジアン $L = T - V$ は
$$L = \frac{1}{2}(M + m)\dot{X}^2 + m\dot{X}\dot{s}\cos\theta + \frac{1}{2}m\dot{s}^2 + mgs\sin\theta$$
となる。各一般化座標についてのオイラー＝ラグランジュ方程式を立てる。

1. $X$ について（$\frac{\partial L}{\partial X} = 0$ より水平運動量保存）：
   $$(M + m)\ddot{X} + m\ddot{s}\cos\theta = 0$$
2. $s$ について：
   $$m\ddot{X}\cos\theta + m\ddot{s} - mg\sin\theta = 0$$

第1式より $\ddot{X} = -\frac{m\cos\theta}{M+m}\ddot{s}$ として第2式に代入すると、
$$\left(1 - \frac{m\cos^2\theta}{M+m}\right)\ddot{s} = g\sin\theta \implies \frac{M + m\sin^2\theta}{M + m}\ddot{s} = g\sin\theta$$
よって
$$\ddot{s} = \frac{(M + m)g\sin\theta}{M + m\sin^2\theta}, \qquad \ddot{X} = -\frac{m g \sin\theta \cos\theta}{M + m\sin^2\theta}$$
を得る（$M \to \infty$ の極限で固定斜面の結果 $\ddot{X} \to 0,\; \ddot{s} \to g\sin\theta$ に一致する）。
:::

:::problem 問14（量子力学・1次元調和振動子への一様電場摂動／難易度：★★★）
質量 $m$、角振動数 $\omega$、電荷 $q$ をもつ1次元量子調和振動子に一様電場 $E$ を印加したハミルトニアン
$$\hat{H} = \hat{H}_0 + \hat{V}, \qquad \hat{H}_0 = \frac{\hat{p}^2}{2m} + \frac{1}{2}m\omega^2 \hat{x}^2, \qquad \hat{V} = -q E \hat{x}$$
を考える。
1. 生成・消滅演算子 $\hat{a}^\dagger, \hat{a}$ を用いて、$n$ 番目の固有状態 $|n\rangle$ に対する1次および2次のエネルギー摂動補正 $E_n^{(1)}, E_n^{(2)}$ を求めよ。
2. ハミルトニアン $\hat{H}$ を平方完成して厳密な固有エネルギーを求め、摂動論の結果と比較せよ。
:::

:::hint
$\hat{x} = \sqrt{\frac{\hbar}{2m\omega}}(\hat{a} + \hat{a}^\dagger)$ であり、$\hat{a}|n\rangle = \sqrt{n}|n-1\rangle$、$\hat{a}^\dagger|n\rangle = \sqrt{n+1}|n+1\rangle$ を用いると、行列要素 $\langle k | \hat{V} | n \rangle$ は $k = n \pm 1$ でのみ非零となる。
:::

:::answer
1. $E_n^{(1)} = 0$、$E_n^{(2)} = -\dfrac{q^2 E^2}{2m\omega^2}$（$n$ によらず一定）
2. 厳密解は $E_n = \hbar\omega\left(n + \dfrac{1}{2}\right) - \dfrac{q^2 E^2}{2m\omega^2}$ となり、2次摂動までの結果が厳密解と完全に一致する（3次以上の補正はすべて $0$）。
:::

:::solution
**1. 1次・2次摂動補正**

無摂動エネルギー固有値は $E_n^{(0)} = \hbar\omega\left(n + \frac{1}{2}\right)$ である。$\hat{x} = \sqrt{\frac{\hbar}{2m\omega}}(\hat{a} + \hat{a}^\dagger)$ より、
$$\langle k | \hat{V} | n \rangle = -qE\sqrt{\frac{\hbar}{2m\omega}}\left(\sqrt{n}\,\delta_{k,n-1} + \sqrt{n+1}\,\delta_{k,n+1}\right)$$

* **1次補正**：対角成分は $k = n$ のため $E_n^{(1)} = \langle n | \hat{V} | n \rangle = 0$。
* **2次補正**：非零の項は $k = n - 1$（$n \ge 1$）と $k = n + 1$ のみである。エネルギー分母は $E_n^{(0)} - E_{n-1}^{(0)} = +\hbar\omega$、$E_n^{(0)} - E_{n+1}^{(0)} = -\hbar\omega$ なので、
  $$\begin{aligned}
  E_n^{(2)} &= \sum_{k \neq n} \frac{|\langle k | \hat{V} | n \rangle|^2}{E_n^{(0)} - E_k^{(0)}} \\
  &= q^2 E^2 \frac{\hbar}{2m\omega}\left(\frac{n}{\hbar\omega} + \frac{n+1}{-\hbar\omega}\right) \\
  &= -\frac{q^2 E^2}{2m\omega^2}
  \end{aligned}$$
  （$n = 0$ の場合も $k = 1$ の項のみが残り、同じ値 $-\frac{q^2 E^2}{2m\omega^2}$ を与える）。

**2. 平方完成による厳密解**

$\hat{x}' = \hat{x} - \frac{qE}{m\omega^2}$ と平行移動すると、$[\hat{x}', \hat{p}] = i\hbar$ は保たれたまま
$$\hat{H} = \frac{\hat{p}^2}{2m} + \frac{1}{2}m\omega^2 (\hat{x}')^2 - \frac{q^2 E^2}{2m\omega^2}$$
と書ける。これは原点のみがずれた調和振動子に定数エネルギー $-\frac{q^2 E^2}{2m\omega^2}$ を加えたものなので、厳密な固有エネルギーは $E_n = \hbar\omega\left(n + \frac{1}{2}\right) - \frac{q^2 E^2}{2m\omega^2}$ となり、2次摂動で厳密解と完全に一致する。
:::

:::problem 問15（統計力学・2準位系の分配関数とショットキー比熱／難易度：★★☆）
互いに相互作用しない $N$ 個の識別可能な粒子からなる系を考える。各粒子はエネルギー $0$ と $\varepsilon$（$\varepsilon > 0$）の2つの非縮退な状態をとる。絶対温度 $T$ のカノニカル分布において、分配関数 $Z$、ヘルムホルツ自由エネルギー $F$、内部エネルギー $U$、および定積比熱 $C$ を求めよ（$\beta = \frac{1}{k_B T}$ とする）。
:::

:::hint
1粒子分配関数 $Z_1 = 1 + e^{-\beta\varepsilon}$ に対し、系全体では $Z = Z_1^N$ となる。内部エネルギーは $U = -\frac{\partial \ln Z}{\partial \beta}$、比熱は $C = \frac{\partial U}{\partial T}$ から計算し、$\cosh$ を使って整理すると見通しがよい。
:::

:::answer
$$Z = \left(1 + e^{-\beta\varepsilon}\right)^N, \qquad F = -N k_B T \ln\left(1 + e^{-\beta\varepsilon}\right)$$
$$U = \frac{N\varepsilon}{e^{\beta\varepsilon} + 1}, \qquad C = N k_B \left(\frac{\varepsilon}{2 k_B T}\right)^2 \frac{1}{\cosh^2\left(\dfrac{\varepsilon}{2 k_B T}\right)}$$
:::

:::solution
1粒子あたりの分配関数は $Z_1 = e^{-\beta\cdot 0} + e^{-\beta\varepsilon} = 1 + e^{-\beta\varepsilon}$ である。$N$ 個の粒子は独立かつ識別可能なので、全体の分配関数は
$$Z = Z_1^N = \left(1 + e^{-\beta\varepsilon}\right)^N$$
ヘルムホルツ自由エネルギーは $F = -k_B T \ln Z = -N k_B T \ln\left(1 + e^{-\beta\varepsilon}\right)$ となる。

内部エネルギー $U$ は
$$U = -\frac{\partial \ln Z}{\partial \beta} = -N \frac{-\varepsilon e^{-\beta\varepsilon}}{1 + e^{-\beta\varepsilon}} = \frac{N\varepsilon}{e^{\beta\varepsilon} + 1}$$
これを温度 $T$ で微分して定積比熱 $C$ を求める（$\frac{d\beta}{dT} = -\frac{1}{k_B T^2}$ に注意）。
$$\begin{aligned}
C &= \frac{\partial U}{\partial \beta}\frac{d\beta}{dT} = \frac{-N\varepsilon^2 e^{\beta\varepsilon}}{(e^{\beta\varepsilon} + 1)^2}\left(-\frac{1}{k_B T^2}\right) \\
&= N k_B \left(\frac{\varepsilon}{k_B T}\right)^2 \frac{e^{\beta\varepsilon}}{(e^{\beta\varepsilon} + 1)^2} \\
&= N k_B \left(\frac{\varepsilon}{2 k_B T}\right)^2 \frac{4}{\left(e^{\beta\varepsilon/2} + e^{-\beta\varepsilon/2}\right)^2} \\
&= N k_B \left(\frac{\varepsilon}{2 k_B T}\right)^2 \operatorname{sech}^2\left(\frac{\varepsilon}{2 k_B T}\right)
\end{aligned}$$
低温（$T \to 0$）と高温（$T \to \infty$）の双方で $C \to 0$ となり、中間の温度 $k_B T \approx 0.417\varepsilon$ で極大値（ショットキー異常）を示す。
:::

:::problem 問16（電磁気学・一様帯電球の電位と静電エネルギー／難易度：★★☆）
真空中に半径 $R$、総電荷 $Q$ が一様に分布した絶縁体球がある（無限遠を電位の基準 $V(\infty) = 0$ とする）。
1. 球の中心からの距離 $r$ における電場の大きさ $E(r)$ と電位 $V(r)$ を、$r \le R$ と $r > R$ に分けて求めよ。
2. この電荷分布がもつ全静電エネルギー $U$ を、電場エネルギー密度 $\frac{1}{2}\varepsilon_0 E^2$ の全空間積分によって求めよ。
:::

:::hint
ガウスの法則から球内は $E \propto r$、球外は $E \propto r^{-2}$ となる。全静電エネルギーは球内 $0 \le r \le R$ と球外 $R \le r < \infty$ の2区間に分けて積分する。
:::

:::answer
1. 電場と電位：
   $$E(r) = \begin{cases} \dfrac{Q r}{4\pi\varepsilon_0 R^3} & (r \le R) \\[8pt] \dfrac{Q}{4\pi\varepsilon_0 r^2} & (r > R) \end{cases}, \qquad
   V(r) = \begin{cases} \dfrac{Q(3R^2 - r^2)}{8\pi\varepsilon_0 R^3} & (r \le R) \\[8pt] \dfrac{Q}{4\pi\varepsilon_0 r} & (r > R) \end{cases}$$
2. 全静電エネルギー：
   $$U = \frac{3 Q^2}{20\pi\varepsilon_0 R}$$
:::

:::solution
**1. 電場と電位**

電荷密度は $\rho = \frac{Q}{\frac{4}{3}\pi R^3}$ である。球対称性より半径 $r$ の球面にガウスの法則 $4\pi r^2 E(r) = \frac{Q_{\text{in}}}{\varepsilon_0}$ を適用すると、
* $r > R$：$Q_{\text{in}} = Q$ より $E(r) = \frac{Q}{4\pi\varepsilon_0 r^2}$。電位は $V(r) = \int_r^\infty E(r')\,dr' = \frac{Q}{4\pi\varepsilon_0 r}$。
* $r \le R$：$Q_{\text{in}} = Q\frac{r^3}{R^3}$ より $E(r) = \frac{Q r}{4\pi\varepsilon_0 R^3}$。電位は境界 $r = R$ での連続性を用いて、
  $$\begin{aligned}
  V(r) &= V(R) + \int_r^R \frac{Q r'}{4\pi\varepsilon_0 R^3}\,dr' \\
  &= \frac{Q}{4\pi\varepsilon_0 R} + \frac{Q(R^2 - r^2)}{8\pi\varepsilon_0 R^3} = \frac{Q(3R^2 - r^2)}{8\pi\varepsilon_0 R^3}
  \end{aligned}$$

**2. 全静電エネルギー**

$U = \int_0^\infty \frac{1}{2}\varepsilon_0 E(r)^2 \cdot 4\pi r^2\,dr$ を球内 $U_{\text{in}}$ と球外 $U_{\text{out}}$ に分けて計算する。
$$U_{\text{in}} = \frac{Q^2}{8\pi\varepsilon_0 R^6}\int_0^R r^4\,dr = \frac{Q^2}{40\pi\varepsilon_0 R}$$
$$U_{\text{out}} = \frac{Q^2}{8\pi\varepsilon_0}\int_R^\infty \frac{dr}{r^2} = \frac{Q^2}{8\pi\varepsilon_0 R}$$
よって合計は
$$U = U_{\text{in}} + U_{\text{out}} = \left(\frac{1}{40} + \frac{1}{8}\right)\frac{Q^2}{\pi\varepsilon_0 R} = \frac{3 Q^2}{20\pi\varepsilon_0 R}$$
（検算として $U = \frac{1}{2}\int_{r \le R} \rho V(r)\,dV$ を計算しても同じ結果を得る）。
:::

---

## 第5章　最適化・数値解析・アルゴリズム・信号処理

:::problem 問17（凸最適化・KKT条件とラグランジュ双対問題／難易度：★★☆）
次の凸二次計画問題を考える。
$$\min_{x_1, x_2 \in \mathbb{R}} \; f(x_1, x_2) = (x_1 - 3)^2 + (x_2 - 2)^2$$
$$\text{subject to} \quad x_1 + x_2 \le 3, \quad x_1 \ge 0, \quad x_2 \ge 0$$
1. KKT 条件を用いて大域的最適解 $(x_1^*, x_2^*)$ と最適値 $f^*$、および対応するラグランジュ乗数を求めよ。
2. 非負制約を除いた主問題（$x_1 + x_2 \le 3$ のみ）に対するラグランジュ双対関数 $g(\mu)$ を求め、強双対性が成立することを確認せよ。
:::

:::hint
無制約最小解 $(3, 2)$ は制約 $x_1 + x_2 \le 3$ を満たさないため、最適解は境界直線 $x_1 + x_2 = 3$ 上に存在する。
:::

:::answer
1. 最適解 $(x_1^*, x_2^*) = (2, 1)$、最適値 $f^* = 2$、ラグランジュ乗数 $\mu_1^* = 2$（非負制約の乗数は $\mu_2^* = \mu_3^* = 0$）
2. 双対関数 $g(\mu) = -\dfrac{1}{2}\mu^2 + 2\mu$（$\mu \ge 0$）。最大値は $\mu^* = 2$ で $g(2) = 2 = f^*$ となり強双対性が成り立つ。
:::

:::solution
**1. KKT 条件による解法**

目的関数は強凸関数、制約集合は空でない多面体（スレーター条件を満たす）なので、KKT 条件は大域的最適性の必要十分条件である。ラグランジアンを
$$L(x_1, x_2, \mu_1, \mu_2, \mu_3) = (x_1 - 3)^2 + (x_2 - 2)^2 + \mu_1(x_1 + x_2 - 3) - \mu_2 x_1 - \mu_3 x_2$$
とおく。無制約解 $(3, 2)$ は $3 + 2 > 3$ より実行不可能なので、不等式 $x_1 + x_2 \le 3$ は有効（active）となり $x_1 + x_2 = 3$、$\mu_1 > 0$ と予想される。$x_1 > 0, x_2 > 0$ を仮定すると相補性条件より $\mu_2 = \mu_3 = 0$ となり、停留条件は
$$\frac{\partial L}{\partial x_1} = 2(x_1 - 3) + \mu_1 = 0, \qquad \frac{\partial L}{\partial x_2} = 2(x_2 - 2) + \mu_1 = 0$$
ゆえに $x_1 = 3 - \frac{\mu_1}{2}$、$x_2 = 2 - \frac{\mu_1}{2}$。これを $x_1 + x_2 = 3$ に代入すると $5 - \mu_1 = 3 \implies \mu_1^* = 2$。

したがって $x_1^* = 2 > 0$、$x_2^* = 1 > 0$、$\mu_1^* = 2 > 0$ となりすべての KKT 条件を満たす。最適値は $f^* = (2 - 3)^2 + (1 - 2)^2 = 2$ である。

**2. ラグランジュ双対関数と強双対性**

$\mu \ge 0$ に対して $L(x_1, x_2, \mu) = (x_1 - 3)^2 + (x_2 - 2)^2 + \mu(x_1 + x_2 - 3)$ を最小化する $(x_1, x_2)$ は $x_1 = 3 - \frac{\mu}{2}$、$x_2 = 2 - \frac{\mu}{2}$ である。代入すると、
$$\begin{aligned}
g(\mu) &= \inf_{x_1, x_2} L(x_1, x_2, \mu) \\
&= \frac{\mu^2}{4} + \frac{\mu^2}{4} + \mu(2 - \mu) = -\frac{1}{2}\mu^2 + 2\mu
\end{aligned}$$
これは上に凸の2次関数であり、$\mu \ge 0$ 上で $\mu^* = 2$ のとき最大値 $g(2) = -2 + 4 = 2 = f^*$ をとる。よって強双対性が成立している。
:::

:::problem 問18（数値解析・ニュートン法の2次収束／難易度：★★☆）
方程式 $f(x) = x^2 - 2 = 0$ の正の解 $\alpha = \sqrt{2}$ をニュートン法 $x_{k+1} = x_k - \frac{f(x_k)}{f'(x_k)}$ で求める。
1. 誤差 $e_k = x_k - \sqrt{2}$ について、厳密な漸化式 $e_{k+1} = \frac{e_k^2}{2x_k}$ を導き、2次収束することを示せ。
2. 初期値 $x_0 = \frac{3}{2}$ から始めて $x_1, x_2, x_3$ を既約分数で求め、誤差の急速な減少を確認せよ。
:::

:::hint
$x_{k+1} = \frac{1}{2}\left(x_k + \frac{2}{x_k}\right)$ の両辺から $\sqrt{2}$ を引いて通分すると、分子が $(x_k - \sqrt{2})^2$ となる。
:::

:::answer
1. $e_{k+1} = \dfrac{e_k^2}{2x_k}$。$x_k \ge \sqrt{2}$ より $0 \le e_{k+1} \le \dfrac{e_k^2}{2\sqrt{2}}$ となり2次収束する。
2. $x_1 = \dfrac{17}{12}$、$x_2 = \dfrac{577}{408}$、$x_3 = \dfrac{665857}{470832}$（$x_3 \approx 1.4142135624$ で小数第10位まで一致）。
:::

:::solution
**1. 誤差漸化式と2次収束**

$f'(x) = 2x$ よりニュートン反復式は $x_{k+1} = x_k - \frac{x_k^2 - 2}{2x_k} = \frac{x_k^2 + 2}{2x_k}$ である。両辺から $\sqrt{2}$ を引くと、
$$e_{k+1} = x_{k+1} - \sqrt{2} = \frac{x_k^2 - 2\sqrt{2}x_k + 2}{2x_k} = \frac{(x_k - \sqrt{2})^2}{2x_k} = \frac{e_k^2}{2x_k}$$
$x_0 > 0$ ならば相加・相乗平均の関係より $k \ge 1$ で常に $x_k = \frac{1}{2}\left(x_{k-1} + \frac{2}{x_{k-1}}\right) \ge \sqrt{2}$ が成り立つ。したがって $0 \le e_{k+1} \le \frac{1}{2\sqrt{2}}e_k^2$ となり、$e_k \to 0$（2次収束）する。

**2. 具体的な反復計算**

| 反復 $k$ | 分数表示 $x_k$ | 小数近似値 | 絶対誤差 $|x_k - \sqrt{2}|$ |
| :---: | :---: | :---: | :---: |
| $0$ | $3/2$ | $1.5000000000$ | $8.58 \times 10^{-2}$ |
| $1$ | $17/12$ | $1.4166666667$ | $2.45 \times 10^{-3}$ |
| $2$ | $577/408$ | $1.4142156863$ | $2.12 \times 10^{-6}$ |
| $3$ | $665857/470832$ | $1.4142135624$ | $1.59 \times 10^{-12}$ |

1回の反復ごとに有効数字の桁数が約2倍に増えていることが確認できる。
:::

:::problem 問19（アルゴリズム・マスター定理による漸化式解析／難易度：★★☆）
次の4つの分割統治アルゴリズムの計算量漸化式（$T(1) = \Theta(1)$）について、マスター定理を用いて漸近計算量を $\Theta$ 記法で求めよ。
1. $T_1(n) = 2T_1(n/2) + n$
2. $T_2(n) = 4T_2(n/2) + n$
3. $T_3(n) = 3T_3(n/2) + n^2$
4. $T_4(n) = 2T_4(n/2) + n\log_2 n$

また、漸化式 $T_1(n)$ に対応するマージソート風の再帰構造を Python で示せ。
:::

:::hint
$T(n) = a T(n/b) + f(n)$ に対して臨界指数 $c_{\mathrm{crit}} = \log_b a$ を計算し、$f(n)$ と $n^{c_{\mathrm{crit}}}$ の増大度を比較する。4番は拡張マスター定理（$f(n) = \Theta(n^{\log_b a}\log^k n) \implies T(n) = \Theta(n^{\log_b a}\log^{k+1} n)$）を用いる。
:::

:::answer
1. $T_1(n) = \Theta(n\log n)$
2. $T_2(n) = \Theta(n^2)$
3. $T_3(n) = \Theta(n^2)$
4. $T_4(n) = \Theta(n\log^2 n)$
:::

:::solution
各漸化式に対して $a, b$ と臨界多項式 $n^{\log_b a}$ を比較する。

| 漸化式 | $a, b$ | $n^{\log_b a}$ | 適用ケース | 漸近計算量 |
| :--- | :---: | :---: | :--- | :---: |
| $2T(n/2) + n$ | $2, 2$ | $n^1$ | Case 2（同オーダー） | $\Theta(n\log n)$ |
| $4T(n/2) + n$ | $4, 2$ | $n^2$ | Case 1（葉が支配） | $\Theta(n^2)$ |
| $3T(n/2) + n^2$ | $3, 2$ | $n^{\log_2 3} \approx n^{1.585}$ | Case 3（根が支配） | $\Theta(n^2)$ |
| $2T(n/2) + n\log n$ | $2, 2$ | $n^1$ | 拡張 Case 2（$k=1$） | $\Theta(n\log^2 n)$ |

* **3番の正則条件の確認**：$f(n) = n^2$ に対して $a f(n/b) = 3(n/2)^2 = \frac{3}{4}n^2 \le c\, f(n)$ が $c = \frac{3}{4} < 1$ で成立するため、Case 3 が厳密に適用できる。

**$T_1(n)$ の実装例（Python：マージソート）**

```python
def merge_sort(arr):
    if len(arr) <= 1:
        return arr
    mid = len(arr) // 2
    left = merge_sort(arr[:mid])
    right = merge_sort(arr[mid:])
    res, i, j = [], 0, 0
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            res.append(left[i]); i += 1
        else:
            res.append(right[j]); j += 1
    return res + left[i:] + right[j:]
```
:::

:::problem 問20（信号処理・離散フーリエ変換とパーセバルの定理／難易度：★★☆）
長さ $N = 4$ の離散時間信号 $\mathbf{x} = (x_0, x_1, x_2, x_3)^T = (1, 2, 0, 1)^T$ に対する離散フーリエ変換（DFT）
$$X_k = \sum_{n=0}^{3} x_n \, \omega_4^{nk}, \qquad \omega_4 = e^{-i\frac{2\pi}{4}} = -i \qquad (k = 0, 1, 2, 3)$$
を考える。
1. 4点 DFT 行列 $F_4$ を具体的に書き下し、$\mathbf{X} = F_4 \mathbf{x}$ を求めよ。
2. パーセバルの等式 $\sum_{n=0}^{3} |x_n|^2 = \frac{1}{4}\sum_{k=0}^{3} |X_k|^2$ が成立することを計算により確認せよ。
:::

:::hint
$\omega_4 = -i$ のべき乗は $1, -i, -1, i$ と周期4で循環する。DFT 行列 $F_4$ は $\frac{1}{4}F_4^* F_4 = I_4$ を満たす（ユニタリ行列の定数倍）。
:::

:::answer
1. DFT 行列および変換結果：
   $$F_4 = \begin{pmatrix}
   1 & 1 & 1 & 1 \\
   1 & -i & -1 & i \\
   1 & -1 & 1 & -1 \\
   1 & i & -1 & -i
   \end{pmatrix}, \qquad \mathbf{X} = \begin{pmatrix} 4 \\ 1 - i \\ -2 \\ 1 + i \end{pmatrix}$$
2. 左辺・右辺ともに $6$ となりパーセバルの等式が成立する。
:::

:::solution
**1. 4点 DFT の計算**

$\omega_4^0 = 1,\; \omega_4^1 = -i,\; \omega_4^2 = -1,\; \omega_4^3 = i$ より、$(k, n)$ 成分が $\omega_4^{nk}$ である $4 \times 4$ 行列 $F_4$ を $\mathbf{x} = (1, 2, 0, 1)^T$ に掛けると、
$$\begin{aligned}
X_0 &= 1 + 2 + 0 + 1 = 4 \\
X_1 &= 1 - 2i + 0 + i = 1 - i \\
X_2 &= 1 - 2 + 0 - 1 = -2 \\
X_3 &= 1 + 2i + 0 - i = 1 + i
\end{aligned}$$
実数信号であるため、$X_3 = \overline{X_1}$ という共役対称性が成り立っている。

**2. パーセバルの等式の確認**

* 時間領域エネルギー（左辺）：
  $$\sum_{n=0}^{3} |x_n|^2 = 1^2 + 2^2 + 0^2 + 1^2 = 6$$
* 周波数領域エネルギー（右辺）：
  $$\frac{1}{4}\sum_{k=0}^{3} |X_k|^2 = \frac{1}{4}\left(4^2 + |1-i|^2 + (-2)^2 + |1+i|^2\right) = \frac{1}{4}(16 + 2 + 4 + 2) = \frac{24}{4} = 6$$

両辺が一致することが確認できた。

**基数2の簡易FFT確認コード（Python）**

```python
import cmath

def fft(x):
    n = len(x)
    if n <= 1:
        return x
    even = fft(x[0::2])
    odd = fft(x[1::2])
    tw = [cmath.exp(-2j * cmath.pi * k / n) * odd[k] for k in range(n // 2)]
    return [even[k] + tw[k] for k in range(n // 2)] + [even[k] - tw[k] for k in range(n // 2)]

print(fft([1, 2, 0, 1]))
```
:::

[newpage]

:::column 変換ツールの検証チェックリスト
このサンプルファイルを `StemWorkbookTool` で変換したあと、以下を確認すると各形式の不具合を網羅的に発見できます。

1. **解答配置モード**：`settings.txt` の `ANSWER_MODE` を `nextpage` / `end_of_book` / `end_of_chapter` / `inline` / `hide` に切り替えて相互リンクや改ページが正常に動くか。
2. **数式描画**：`aligned`・`pmatrix`・`cases`・積分・分数・偏微分が EPUB / KEPUB / KFX / 6インチPDF で崩れず、右端が見切れていないか。
3. **その他要素**：表（問18・問19）、Python コードブロック（問19・問20）、箇条書き、目次（全5章）が正しく表示されるか。
:::

# XR Pitching Simulator

Meta Quest 3 向けの VR 投球シミュレーターです。Godot 4.6 + [godot-xr-tools](https://github.com/GodotVR/godot-xr-tools) を使い、コントローラを実際に振りかぶって投げる動作だけでボールを投げられます。投げた先には「ストラックアウト」風の的があり、当てて遊べます。

## 特徴

- **投球モーションキャプチャ**: トリガーを握るとボールを掴み、振りかぶって離すとそのときの手の速度・回転がそのままボールの初速・回転に反映されます（`XRToolsVelocityAverager` を使用）。
- **両手対応**: 右手・左手どちらのコントローラでも掴んで投げられるので、左利きの人でもプレイできます。
- **ストラックアウト的**: 1〜9の番号が付いた9枚のパネルが3×3のグリッドで浮かんでおり、ボールが当たると後ろに倒れます。
- **リセット操作**: どちらのコントローラの A/X ボタンを押しても、倒れたパネルが一斉に元の位置へ戻ります。
- **飛球トレイル演出**: 投げたボールの軌道に沿って光る残像が一定間隔で残り、ボールがどこを飛んでいったか視覚的に追いやすくなっています。

## 必要環境

- [Godot Engine 4.6.3](https://godotengine.org/) (`.stable`)
- Android 用エクスポートテンプレート（Gradle ビルド有効、`android/` 以下にビルドテンプレートを展開済み）
- Meta Quest 3 実機（OpenXR / Android、Wi-Fi 経由の `adb` 接続を想定）
- Java 17 / Android SDK / デバッグ用 keystore（Godot エディタの設定で構成済み）

## 操作方法

| 操作 | 内容 |
| --- | --- |
| トリガーを握る | 手元にボールを生成して掴む |
| 振りかぶってトリガーを離す | 手の動きの速度・回転に応じてボールを投げる |
| A/X ボタン | 倒れたストラックアウトの的をすべて元に戻す |

左右どちらのコントローラでも上記の操作が行えます。

## ビルド & 実機への転送

1. Godot エディタでプロジェクトを開き、メニューから書き出すか、以下のように CLI からエクスポートします。

   ```bash
   /Applications/Godot.app/Contents/MacOS/Godot \
     --headless --path . \
     --export-debug "Meta Quest 3" android/XRPitchingSimulator.apk
   ```

2. Quest 3 とワイヤレス ADB で接続し、APK をインストールします。

   ```bash
   adb connect <Quest 3 の IP アドレス>:5555
   adb install -r android/XRPitchingSimulator.apk
   ```

   初回のみ、Quest 本体で USB 接続中に `adb tcpip 5555` を実行してワイヤレスデバッグを有効にしておく必要があります。

## プロジェクト構成

```
scenes/
  main.tscn          ... メインシーン（XR リグ、マウンド、的、地面など）
  ball.tscn          ... ボールのシーン
scripts/
  throw_controller.gd ... コントローラへの投球ロジック（左右両方にアタッチ）
  ball.gd             ... ボールの寿命管理 & 飛球トレイル演出
  strike_out_target.gd... ストラックアウトの的（9枚グリッド）の生成・リセット管理
  strike_out_panel.gd ... 的の1パネル分のロジック（命中判定・倒れる/起き上がるアニメーション）
addons/godot-xr-tools/ ... XR 入力・移動などを提供するアドオン
```

## 調整できるパラメータ（主なもの）

- `throw_controller.gd` の `throw_power`: 投球の初速倍率（現在 `1.725`）
- `strike_out_target.gd` の `columns` / `rows` / `panel_size` / `panel_gap` / `grid_center`: 的のレイアウト
- `strike_out_panel.gd` の `fallen_rotation_degrees` / `fall_duration` / `reset_duration`: パネルが倒れる/戻る角度や速さ
- `ball.gd` の `trail_spawn_interval` / `trail_fade_time` / `trail_color`: 飛球トレイルの密度・消える速さ・色
- `scenes/main.tscn` の `Target` ノードの `transform`: 的までの距離（マウンドからの z 座標）

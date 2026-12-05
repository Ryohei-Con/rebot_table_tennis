# reBot teleoperation (LeRobot 0.7.0)

Follower: reBot Arm B601 (DM or RS) / Leader: reBot Arm 102

## 1. 初回のみ: セットアップ

```bash
cd ~/rebot_teleop
pixi install
pixi run verify
```

### brltty の削除 (必須)

Ubuntu 22.04 の点字ディスプレイ用デーモン `brltty` が、リーダーの CH340 (`1a86:7523`) を
横取りして `/dev/ttyUSB0` が消えます。削除してからリーダーの USB を挿し直してください。

```bash
sudo apt remove brltty
ls -l /dev/ttyUSB*
```

## 2. `config.env` を確認

| 変数 | 内容 |
| --- | --- |
| `MOTOR_FAMILY` | `dm` (B601-DM) か `rs` (B601-RS)。**実機に合わせる** |
| `FOLLOWER_PORT` | 空なら dm: `/dev/ttyACM0`、rs: `can0` |
| `LEADER_PORT` | `/dev/ttyUSB0` |
| `CAMERAS` | 接続中の RealSense D435i を `front` として設定済み |
| `REPO_ID`, `TASK`, `NUM_EPISODES` ... | 記録の設定 |

ポートは `pixi run find-port` で調べられます。
SO-101 などの USB シリアル機器も `/dev/ttyACM*` になるので、番号を確認してください。

### RS の場合のみ: CAN を起動 (再起動・抜き差しのたびに必要)

```bash
sudo ip link set can0 up type can bitrate 1000000
```

## 3. キャリブレーション (初回のみ)

アームをしっかり固定してください。**トルクが切れるとアームは自重で落ちるので手で支えます。**
各アームをゼロ姿勢にしてグリッパを閉じ、Enter を押します (ゼロ姿勢は Seeed Wiki を参照)。

```bash
pixi run calibrate-follower
pixi run calibrate-leader
```

保存先は `~/.cache/huggingface/lerobot/calibration/`。

### `ensure_mode failed: register 10 write ack not received` が出る場合 (DM)

応答しないモーターがあります。他の `lerobot-*` を終了してから、次で確認します
(モーターの有効化も書き込みもしません)。

```bash
pixi run check-follower
```

全 7 個 (`0x01`〜`0x07`) が `OK` になる必要があります。途中の ID から先が `NG` なら、
その手前の関節との間の配線、主電源、該当モーターの ID 設定を確認してください。

## 4. テレオペ

開始前に両アームをゼロ姿勢付近に揃え、最初は小さく動かして各関節の向きを確認してください。
終了は Ctrl+C。終了時にフォロワーのトルクが切れるので支えてください。

```bash
pixi run teleoperate
pixi run teleoperate --robot.max_relative_target=5   # 1指令あたりの移動量を制限 (初回推奨)
MOTOR_FAMILY=rs pixi run teleoperate                 # 設定の一時上書き
```

### 途中で止まる場合 (rerun 表示)

`re_quota_channel ... Sender has been blocked` が出て止まるのは、rerun ビューアが
受信しきれず制御ループが待たされているためです。この PC では、画像を非圧縮・30Hz で送ると
安定して表示できたので、既定を `DISPLAY_DATA=true` `DISPLAY_COMPRESSED=false` `TELEOP_FPS=30` にしています
(JPEG 圧縮すると画像が黒くなりました)。止まる場合は表示を切ってください。
表示したい場合は、データ量を減らして試してください (JPEG 圧縮は既定で有効)。

```bash
DISPLAY_DATA=false pixi run teleoperate
```

止まったら、フォロワーを支えてから Ctrl+C。ビューアが残っていれば `pkill -f rerun_cli/rerun`。

## 5. 記録

```bash
pixi run record                                      # data/<REPO_ID>/ に保存
REPO_ID=local/pick_cube TASK="Pick up the cube" pixi run record
pixi run record --resume=true                        # 既存データセットに追加
```

- 同じ `REPO_ID` で `--resume=true` なしに再実行するとエラーになります。
  接続に失敗した回も空の `data/<REPO_ID>/` が残るので、何も記録していなければ削除してください。
- キー操作: → エピソードを終了して次へ / ← 撮り直し / Esc 終了
- Hub へ上げる場合は `pixi run hf auth login` の後、`REPO_ID=<user>/<name> PUSH_TO_HUB=true`。

## 素の LeRobot コマンドを直接使う

```bash
pixi shell
lerobot-teleoperate \
  --robot.type=rebot_b601_follower --robot.motor_family=dm \
  --robot.port=/dev/ttyACM0 --robot.id=follower1 \
  --teleop.type=rebot_102_leader --teleop.port=/dev/ttyUSB0 --teleop.id=leader1

lerobot-record \
  --robot.type=rebot_b601_follower --robot.motor_family=dm \
  --robot.port=/dev/ttyACM0 --robot.id=follower1 \
  --robot.cameras='{front: {type: intelrealsense, serial_number_or_name: "138422075876", width: 640, height: 480, fps: 30}}' \
  --teleop.type=rebot_102_leader --teleop.port=/dev/ttyUSB0 --teleop.id=leader1 \
  --dataset.repo_id=local/rebot_demo --dataset.single_task="Pick up the cube" \
  --dataset.num_episodes=5 --dataset.push_to_hub=false
```

素の `lerobot-record` は `repo_id` の末尾に日時を付けます (`--dataset.no_stamp=true` で無効化)。

## 参考

- https://huggingface.co/docs/lerobot/en/rebot_b601
- https://wiki.seeedstudio.com/rebot_arm_b601_dm_lerobot/
- https://wiki.seeedstudio.com/rebot_arm_b601_rs_lerobot/

# OpenLET 具身数据操作挑战赛 比赛手册（离线副本）

> 来源：<https://openlet.openatom.tech/events/openlet>（`/api/v1/events/openlet` 返回的官方手册）
> 抓取时间：2026-11-29。内容仅供团队离线查阅，**以赛事官网最新版本为准**。
> 安全处理：离线副本已移除官方 OSS 下载链接中的临时签名参数；下载请从官网手册获取有效签名链接。

---

## 赛事简介

**参赛要求：**本赛事以 VLA（Vision-Language-Action）模型为主要技术路线，参赛作品须以模型驱动方式完成感知、决策与动作生成；仅依赖规则、脚本、硬编码或传统控制流程、未使用模型驱动方法的非模型驱动作品，不符合赛事要求。

本赛事支持代码分为基准代码（[LeTools-Learning](https://github.com/LejuRobotics/LeTools-Learning) 仓库，分支：`main`）、仿真器（[kuavo-ros-opensource](https://github.com/LejuRobotics/kuavo-ros-opensource) 仓库，分支：`opensource/openlet_embodied_ai_challenge_2026`）两大部分。功能一览如下：

> 仿真器基于 MuJoCo，自带真实的机器人模型，以真实的物理学还原效果； 支持 rosbag 到 LeRobot 的数据转换； IL 模型训练框架（DP、ACT）； 模拟器部署接口以及自动、准确的评分系统； 真机认证和部署接口。

### 参赛准备

**现在是冬季赛阶段：冬季只开放仿真赛；真机评测计划在春季赛开放。**

1. **[赛事报名](https://openlet.openatom.tech/events/openlet/register)** 队长进入赛事页面创建队伍，填写队伍和成员信息，然后将系统生成的邀请链接发送给队员；队员登录后打开链接并确认加入。所有成员确认后，由队长提交报名。 报名后加入 QQ 讨论群 1003220737，群备注改为“团队名称-个人姓名”，以便收到赛事通知和技术答疑。
2. **[赛事数据](https://openlet.openatom.tech/events/openlet#manual-section-12)** 训练将用到的数据集详细信息
3. **[安装训练指南](https://openlet.openatom.tech/events/openlet#manual-section-10)** 赛事基准代码的安装及使用方法
4. **[提交说明](https://openlet.openatom.tech/events/openlet#manual-section-11)**
    1. 模型提交详细信息：仿真赛中，每个任务每天有 3 次有效提交次数，无效提交不计入提交次数。

### 赛季与榜单

| 赛季 | 时间 | 赛项 |
| --- | --- | --- |
| 2026 冬季赛 | 2026 年 9 月 29 日至 12 月 31 日 | 仿真赛 |
| 2027 春季赛 | 2027 年 1 月 1 日至 3 月 31 日 | 仿真赛、达到解锁条件后的真机赛 |

每项任务满分 100 分。春季综合成绩按仿真 30%、真机 70% 折算为 100 分；冬季不以尚未开放的真机成绩计分。月榜、赛季榜分别结算，两个赛季的任务分数不直接相加。城市榜用于展示城市归属队伍的表现，城市汇总规则以正式公告为准。

春季真机赛需先满足仿真解锁条件，具体分数线尚未公布。正式真机评测由官方主场执行，已完成调试的队伍无需到场练习也可按规则提交。

### 赛项任务

赛事设置三个工业场景任务，分别在仿真赛和真机赛阶段开放，具体开放时间以赛事通知为准。

#### 任务一：零件取放拨杆

##### 任务目标

使用具身智能工具完成零件分类，并将拨杆拨至指定位置。

##### 真实场景

下图展示了该任务对应的工业现场参考：机器人在生产线附近对零件和料箱进行操作。

*工业场景参考图。*

##### 仿真场景

下图展示了该任务对应的仿真比赛场景：机器人在工作台上抓取零件，并完成拨杆操作。

*仿真比赛场景。*

##### 评分要点

- **场景与物件数量**：零件 3 个，随机摆放于物料箱内；配置目标区域 1 处、拨杆 1 个及传送带 1 条。
- **动作完成度与得分**：从箱中成功抓取1个零件得10分，共30分；将1个零件正确放置到目标区域得15分，共45分；完成拨杆操作，将物料箱送入传送带得25分。
- **双手协作方式**：双手任务。
- **末端类型**：黑漫灵巧手。
- **随机变化内容**：场景光照变化；零件位置 ±10 cm；零件颜色变化；零件目标位置 ±10 cm 变化；拨杆位置 ±10 cm 变化。
- **超时扣分与终止规则**：超时后每秒扣 0.5 分，超时扣分上限 10 分。

#### 任务二：双臂协同搬箱

##### 任务目标

使用双臂拆取不同高度的塑料箱，完成搬运并将其放入指定区域。

##### 真实场景

下图展示了该任务对应的工业现场参考：机器人使用双臂对不同位置和高度的料箱进行搬运。

*工业场景参考图。*

##### 仿真场景

下图展示了该任务对应的仿真比赛场景：机器人使用双臂搬运塑料箱，并将其放置到指定位置。

*仿真比赛场景。*

##### 评分要点

- **场景与物件数量**：塑料箱 2 个，初始桌面上放置 2 个塑料箱，位于机器人身前。
- **动作完成度与得分**：机器人稳定抓取塑料箱得10分，共20分；搬运物料箱到目标位置，每个20分，共40分；将塑料箱放置到目标传送带上，每个15分，共30分；全部完成得奖励10分。
- **双手协作方式**：双手分别抓取塑料箱左右两侧，协同完成抬升、搬运与放置。
- **末端类型**：黑漫灵巧手。
- **随机变化内容**：场景光照变化；塑料箱初始位置 ±10 cm；塑料箱颜色变化；目标位置 ±10 cm 变化。
- **超时扣分与终止规则**：超时后每秒扣 1 分，超时扣分上限 20 分。

#### 任务三：小件循环上料

##### 任务目标

在规定物件范围内抓取不同形状的小件，并将其放入指定上料区域。

##### 真实场景

下图展示了该任务对应的工业现场参考：机器人从料框中抓取小件，并将其送入生产设备的上料位置。

*工业场景参考图。*

##### 仿真场景

下图展示了该任务对应的仿真比赛场景：机器人循环抓取小件，并将其放入指定的上料区域。

*仿真比赛场景。*

##### 评分要点

- **场景与物件数量**：小件 3 个，随机、非堆叠摆放于桌面上。
- **动作完成度与得分**：机器人夹爪抓取小件得5分，共15分；移动到目标区域得15分，共45分；将1个小件放入目标区域得10分，共30分。全部完成得奖励10分。
- **动作流程**：机器人用单手抓取桌面上的小件，移动到目标区域并放置，再返回桌面继续完成小件上料，直到桌面上的小件全部放置完毕。
- **双手协作方式**：单手任务。
- **末端类型**：黑漫灵巧手。
- **随机变化内容**：场景光照变化；小件初始位置 ±10 cm；小件颜色变化；目标位置 ±10 cm 变化。
- **超时扣分与终止规则**：超时后每秒扣 1 分，超时扣分上限 20 分。

## 赛事流程

### 赛事报名

#### 报名流程

1. **登录平台** 队长和队员先注册并登录 OpenLET 账号。
2. **队长创建队伍** 进入赛事页面，点击“队伍报名”，填写队伍信息、负责人信息，并填写队员的姓名和邮箱。队伍人数不能超过赛事上限。
3. **发送邀请链接** 队伍创建成功后，队长复制每位成员对应的邀请链接并发送给成员，队长本人也需要完成确认。
4. **队员接受邀请** 队员登录平台打开邀请链接，填写真实姓名、身份证号、成员身份、所属单位和手机号，并确认加入。登录邮箱不需要与邀请邮箱一致，但账号不能已经加入该赛事的其他队伍。
5. **提交报名** 所有成员确认加入后，队长在队伍页面点击“全部成员确认后提交报名”。队伍状态变为“报名审核中”，审核通过后报名正式完成。
6. **提交评测** 审核通过后，队长或任意已确认队员都可以提交评测作品。作品和成绩会自动归入该队伍。
7. **调整成员** 创建队伍后，队长可以继续邀请、替换成员或转交负责人，但总人数不能超过赛事上限。成员变更后，可能需要重新确认并提交审核。

每队 1—5 人。报名后核对队名和成员，同一赛季每人只加入一支队伍；同一单位可有多队，但成员不能重叠。正式提交前确认队伍信息，避免成绩与队伍归属不一致。报名是否成功，以赛事平台显示的队伍状态为准。

### 安装训练指南

为确保比赛过程顺利，我们提供了数据下载、基准代码、仿真器环境等相关资源，供参赛者使用。请按以下步骤完成安装、配置与本地测试。

#### 1. 安装 LeTools-Learning（基准代码）仓库

此仓库用于数据转换、模型训练、模型部署。请使用 Git 获取最新的 `main` 分支代码：

```
git clone -b main --depth=1 https://github.com/LejuRobotics/LeTools-Learning
```

详细安装及使用步骤请参阅 GitHub 上的对应 [README 文档](https://github.com/LejuRobotics/LeTools-Learning/blob/main/README.md)。

#### 2. 安装 kuavo-ros-opensource（仿真器环境）仓库

此仓库用于运行仿真器。请使用 Git 获取最新的仿真器仓库 `opensource/openlet_embodied_ai_challenge_2026` 分支：

```
git clone -b opensource/openlet_embodied_ai_challenge_2026 --depth=1 https://github.com/LejuRobotics/kuavo-ros-opensource
```

##### 仿真环境 Docker 下载教程

文件已上传到阿里云 OSS，已核对远端文件大小并验证部分内容可以下载。

- 文件名：`kuavo-runtime-delivery-clean-20260923.zip`
- 文件大小：2,506,217,789 字节，约 2.51 GB
- OSS 路径：`oss://leju-openlet/kuavo-runtime-delivery-clean-20260923.zip`
- 下载链接有效期：截至 **2027 年 10 月 16 日 09:38:26（北京时间）**。过期后需重新生成签名链接，文件仍保留在 OSS。

###### 1. 下载文件

[下载地址（对象存储基址）](https://leju-openlet.oss-cn-hangzhou.aliyuncs.com/kuavo-runtime-delivery-clean-20260923.zip)（签名参数请从官网手册获取）

也可以在 Linux 或 macOS 终端运行以下命令，支持断点续传；网络中断后重新执行即可。请确保当前目录至少有 2.51 GB 可用空间。

```
curl --fail --location --retry 3 --continue-at - \
  --output kuavo-runtime-delivery-clean-20260923.zip \
  'https://leju-openlet.oss-cn-hangzhou.aliyuncs.com/kuavo-runtime-delivery-clean-20260923.zip?<从官网手册复制完整签名参数>'
```

###### 2. 验证文件完整性

Linux：

```
sha256sum kuavo-runtime-delivery-clean-20260923.zip
```

macOS：

```
shasum -a 256 kuavo-runtime-delivery-clean-20260923.zip
```

输出的 SHA-256 值应为：

```
e550d6858e26fcfbf4910fde79897a812ba5c7cce80c879a28091beda126c194
```

一致表示下载文件与原始文件内容相同。下载无需配置 AccessKey；持有有效签名链接即可下载。

##### 仿真环境 Docker 使用说明

本文说明如何在 Ubuntu 主机上安装 Docker、启用 NVIDIA GPU 容器支持、加载 Kuavo 环境镜像，以及使用项目仓库中的正式入口完成构建和运行。

###### 1. 环境要求

###### 主机要求

- Linux amd64（x86_64）主机；
- Ubuntu 22.04 或 Ubuntu 24.04；
- NVIDIA GPU，且主机已安装可正常工作的 NVIDIA 驱动；
- 建议至少预留 30 GB 磁盘空间；
- 建议至少 16 GB 内存。正式配置使用 `-j2` 构建时，实测内存峰值约 7 GB。

###### 已验证的软件组合

| 项目 | 已验证版本 |
| --- | --- |
| 主机系统 | Ubuntu 24.04 amd64 |
| Docker Engine | 29.8.0 |
| Docker Compose | 5.5.1（项目入口不依赖 Compose） |
| NVIDIA Driver | 595.91.07 |
| NVIDIA Container Toolkit | 1.20.0 |
| 容器系统 | Ubuntu 20.04 |
| ROS | Noetic |
| MuJoCo Python | 3.2.3 |

Docker 和 NVIDIA Container Toolkit 不要求与表中版本号完全一致，但安装完成后必须通过本文的 Docker、GPU 和镜像检查。

###### 2. 安装 Docker Engine

如果主机已经可以直接执行 `docker version`，跳到第 3 节。

下面使用 Docker 官方 apt 仓库安装：

```
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
```

将当前用户加入 `docker` 组，使项目脚本可以直接调用 Docker：

```
sudo usermod -aG docker "$USER"
newgrp docker
```

`docker` 组拥有较高的主机权限。执行 `newgrp docker` 会进入一个新的 shell；也可以注销并重新登录后再继续。

验证 Docker：

```
docker version
docker info
```

Docker 官方安装文档：[https://docs.docker.com/engine/install/ubuntu/](https://docs.docker.com/engine/install/ubuntu/)

###### 3. 安装 NVIDIA Container Toolkit

先确认主机驱动工作正常：

```
nvidia-smi
```

如果该命令失败，应先安装或修复主机 NVIDIA 驱动，再继续配置容器 GPU。

安装 NVIDIA Container Toolkit：

```
sudo apt-get update
sudo apt-get install -y --no-install-recommends ca-certificates curl gnupg2

curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
  sudo gpg --dearmor -o \
  /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L \
  https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list >/dev/null

sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```

验证安装状态：

```
nvidia-ctk --version
docker info | grep -i runtime
```

NVIDIA 官方安装文档：[https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html)

###### 4. 校验并加载环境镜像

交付目录包含：

- `kuavo-runtime-clean-0.6.1-gpu.tar.gz`：Docker 镜像归档；
- `SHA256SUMS`：镜像归档和 README 的校验值；
- `README.md`：本说明。

如果收到的是 ZIP 和对应的 `.sha256` 文件，先在二者所在目录执行：

```
sha256sum -c kuavo-runtime-delivery-clean-20260923.zip.sha256
unzip kuavo-runtime-delivery-clean-20260923.zip
```

然后进入解压后的交付目录：

```
cd kuavo-runtime-delivery-clean-20260923
sha256sum -c SHA256SUMS
docker load -i kuavo-runtime-clean-0.6.1-gpu.tar.gz
```

确认镜像已加载：

```
docker image inspect kuavo_opensource_mpc_wbc_img:0.6.1-gpu \
  --format 'id={{.Id}} size={{.Size}} workdir={{.Config.WorkingDir}}'
```

预期镜像 ID：

```
sha256:92d33a3a9863a6bf860326a06c4d2a26486d24b04233141d4464d850464c6262
```

检查镜像内的 ROS、MuJoCo 和 GPU：

```
docker run --rm --gpus all \
  --entrypoint bash \
  kuavo_opensource_mpc_wbc_img:0.6.1-gpu \
  -lc 'source /opt/ros/noetic/setup.bash && \
       echo "ROS: $(rosversion -d)" && \
       python3 -c "import mujoco; print(\"MuJoCo:\", mujoco.__version__)" && \
       nvidia-smi --query-gpu=name,driver_version --format=csv,noheader'
```

该命令应输出 `ROS: noetic`、MuJoCo 版本和 NVIDIA GPU 信息。

###### 5. 放置项目源码

推荐把源码放在宿主机的 `~/kuavo-workspace/kuavo-ros-opensource`。实际也可以选择其他有写权限且磁盘空间充足的位置。项目脚本会自动把当前 Git checkout 挂载到容器内固定路径 `/root/kuavo_ws`，因此不要手动把源码复制到镜像中。

先将项目方提供的交付分支名填入 `DELIVERY_BRANCH`，再执行：

```
DELIVERY_BRANCH="opensource/openlet_embodied_ai_challenge_2026"
mkdir -p ~/kuavo-workspace
cd ~/kuavo-workspace
git clone --branch "$DELIVERY_BRANCH" --single-branch \
  https://github.com/LejuRobotics/kuavo-ros-opensource
cd kuavo-ros-opensource
git rev-parse HEAD
```

如果源码由项目方通过其他方式提供，直接进入包含 `run-scene1.sh`、`run-scene2.sh` 和 `run-scene3.sh` 的仓库根目录。

###### 6. 创建容器并构建

以下命令都在宿主机的 `kuavo-ros-opensource` 仓库根目录执行。

首次使用时创建容器：

```
./run-scene1.sh setup
```

该命令创建名为 `kuavo-mpc-wbc` 的持久容器，并把当前仓库挂载到容器内 `/root/kuavo_ws`。同一份源码后续不需要重复创建容器。

从零构建 ROS 工作区：

```
./run-scene1.sh build  # 默认 -j8，首次编译约 10 分钟
```

```
./run-scene1.sh build -j2  # 首次编译约 25 分钟
```

实际耗时取决于机器配置。编译大型 C++ 文件时可能连续数分钟没有新日志，只要命令未退出且主机仍有 CPU 占用，就让构建继续运行。成功时结尾应显示：

```
[build] Summary: All 62 packages succeeded!
```

源码发生需要重新编译的变化后，再次执行同一条 `build` 命令即可增量构建。

###### 7. 启动模型入口

模型入口需要可用的 X11 桌面环境。先确认当前终端已设置显示地址：

```
echo "$DISPLAY"
```

为本次运行设置模型名称。该名称用于标识当前模型：

```
MODEL_NAME="team-model"
```

根据评测任务选择一个入口启动，每次只运行一个：

```
./run-scene1.sh model "$MODEL_NAME"
./run-scene2.sh model "$MODEL_NAME"
./run-scene3.sh model "$MODEL_NAME"
```

入口会启动对应任务的仿真环境、完成场景初始化并等待外部模型。模型推理程序应在另一个终端或进程中启动，并通过赛事规定的 ROS 接口与仿真环境通信。

当终端出现模型仿真环境 ready 的日志后，再启动模型推理程序。保持模型入口所在终端运行；关闭该终端或按 `Ctrl+C` 会结束当前仿真流程。

###### task 与 collect 入口

`task` 运行一次内置任务流程，显示仿真窗口，不录制 rosbag；可选参数为 seed，默认是 1；预置布局共 10 个，使用 1–10 选择。

```
./run-scene1.sh task
./run-scene1.sh task 3  # 选择第 3 个预置布局（1–10）
```

`collect` 自动生成随机布局并运行指定轮数，无仿真窗口，录制 rosbag。以下命令采集 10 轮：

```
./run-scene1.sh collect 10
```

任务 2、3 分别换用 `run-scene2.sh`、`run-scene3.sh`，参数相同。每次只运行一个入口。

###### 8. 查看状态与停止

查看容器和当前模型仿真进程：

```
./run-scene1.sh status
```

停止当前模型仿真相关进程，但保留容器和编译结果：

```
./run-scene1.sh stop
```

停止整个容器：

```
./scene1.sh container-stop
```

容器停止后，再次执行 `setup` 或任一需要容器的正式入口时会复用已有容器。

###### 9. 常见问题

###### Docker 权限错误

如果出现 `permission denied while trying to connect to the Docker daemon`：

```
sudo usermod -aG docker "$USER"
newgrp docker
docker info
```

###### Docker 找不到 GPU

依次检查：

```
nvidia-smi
nvidia-ctk --version
docker info | grep -i runtime
```

然后重新执行第 4 节的镜像 GPU 检查。不要在容器内安装显卡驱动；驱动由宿主机提供，容器通过 NVIDIA Container Toolkit 使用它。

###### 找不到镜像

如果 `setup` 报告找不到 `kuavo_opensource_mpc_wbc_img:0.6.1-gpu`，重新进入环境交付目录执行：

```
docker load -i kuavo-runtime-clean-0.6.1-gpu.tar.gz
```

###### 容器绑定了错误的源码目录

一个 `kuavo-mpc-wbc` 容器只绑定创建它时所在的仓库。如果移动了仓库，或需要运行另一份 checkout，请使用不同的容器名：

```
SCENE1_CONTAINER=kuavo-mpc-wbc-alt ./run-scene1.sh setup
SCENE1_CONTAINER=kuavo-mpc-wbc-alt ./run-scene1.sh build
```

#### 3. 视频教程

*安装与使用视频教程*

#### 4. 本地模型推理测试

请参考 [LeTools-Learning 仓库 main 分支的 README](https://github.com/LejuRobotics/LeTools-Learning)，进行本地模型推理测试。

### 提交说明

在任务对应的提交入口上传当期规定的材料，选择正确赛项和队伍。提交后依次检查：上传完成、评测任务创建、评测成功、成绩归属正确、榜单可见。提交成功不等于评测成功；出现运行错误或零分时查看失败原因，再修复并重新提交。各任务可以分别迭代。

模型提交详细信息：仿真赛中，每个任务每天有 3 次有效提交次数，无效提交不计入提交次数。

#### 仿真赛代码提交与评测

将环境和代码打包为 Docker 镜像提交至比赛官网，评测结果和排行榜将在比赛官网公布。

##### 注意事项

- 最终提交的文件为 zip 压缩包，里面包含两个文件：Docker 镜像 tar 文件、`run_with_gpu.sh`。
- 请各位选手将 tar 文件和 zip 压缩包的名字定义为 `队伍/个人姓名_task{i}`。需要注意的是，`run_with_gpu.sh` 中需要将 `IMAGE_NAME` 和 `CONTAINER_NAME` 也改成对应的名字，以免无法运行。
- 打包镜像前，一定要注意把 `deploy.yaml` 里的配置改好，测试回合数（`eval_episodes`）为 100 回合，最大回合步数（`max_episode_steps`）不超过 700（任务一）、650（任务二）、650（任务三）。
- 提交时，一般情况使用提交结果入口即可正常提交。若文件过大导致上传失败（一般超过 5G 会出现这种情况），请稍后再进行尝试。
- 提交前，请先确认好已经成功加入队伍（包括个人选手）。若提交并获得成绩后更改队伍或加入队伍，之前的成绩会作废。
- 官方评测系统和本地仓库评测系统类似，各位选手提交前可以先在本地测试自己的模型性能，以便随时修改自己的代码。性能调试后再提交，以免过多浪费其他选手的评测资源。
- 提交后，若评测成功，可以在天池竞赛提交页看到自己的分数；若评测失败，会显示评测失败并显示原因，此时请检查提交的文件是否正确。

##### 视频教程（下载打包过程可快进）

*提交与打包视频教程*

**备注：**如果提交或评测过程中遇到任何问题，请先查看 [常见问题](#faq) 部分；若仍无法解决，请与我们的工作人员联系。

##### 配置 Docker 加速，打包环境

###### 1. 配置 Docker 镜像仓库镜像（可选）

从中国境内访问 Docker Hub 可能速度较慢。您可以使用镜像仓库，例如 DaoCloud 或其他公共加速器提供的镜像仓库。

编辑 Docker 配置文件：

```
sudo vim /etc/docker/daemon.json
```

将其内容替换为以下内容：

```
{
  "default-runtime": "nvidia",
  "runtimes": {
    "nvidia": {
      "path": "nvidia-container-runtime",
      "args": []
    }
  },
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://docker.imgdb.de",
    "https://docker-0.unsee.tech",
    "https://docker.hlmirror.com",
    "https://docker.1ms.run",
    "https://func.ink",
    "https://lispy.org",
    "https://docker.xiaogenban1993.com"
  ]
}
```

保存文件并重启 Docker：

```
sudo systemctl daemon-reload
sudo systemctl restart docker
sudo systemctl status docker
```

##### Conda 与 Docker 打包核心流程

本流程使用普通安装，不使用 `pip install -e`，因此打包后不依赖选手机器上的源码绝对路径。

###### 1. 填写路径

把下面路径替换成自己的实际路径：

```
export PROJECT_DIR="/home/zhangyutao/yuto/codes/work/LeTools-Learning" # "/填写/LeTools-Learning"
export SDK_REPO_DIR="/home/zhangyutao/yuto/codes/work/tmp/kuavo-ros-opensource" # "/填写/你的opensource或control仓库"
export LEROBOT_DIR="$PROJECT_DIR/third_party/lerobot"
export SOURCE_ENV="letools"       # 当前已经能运行项目的环境
export ENV_ARCHIVE="$PROJECT_DIR/myenv.tar.gz"
```

检查：

```
test -f "$PROJECT_DIR/setup.py"
test -f "$SDK_REPO_DIR/src/kuavo_humanoid_sdk/setup.py"
test -f "$LEROBOT_DIR/pyproject.toml"
test -d "$PROJECT_DIR/outputs"
```

###### 2. 创建打包环境

```
conda activate "$SOURCE_ENV"
python -m pip install conda-pack
```

设置 SDK 版本：

```
export KUAVO_HUMANOID_SDK_VERSION="$(python -c "from importlib.metadata import version; print(version('kuavo_humanoid_sdk'))")"
```

如果上一步失败，就手动填写 SDK 源码对应的版本：

```
export KUAVO_HUMANOID_SDK_VERSION="填写SDK版本" # 1.4.4abc
```

###### 3. 普通安装本地包

不要加 `-e`：

```
python -m pip install --no-deps --no-build-isolation --force-reinstall \
  "$SDK_REPO_DIR/src/kuavo_humanoid_sdk"

python -m pip install --no-deps --no-build-isolation --force-reinstall \
  "$LEROBOT_DIR"

python -m pip install --no-deps --no-build-isolation --force-reinstall \
  "$PROJECT_DIR"
```

确认没有 editable 包：

```
python -m pip list --editable
```

上面命令不应列出任何包。然后加载 ROS 环境并测试。SDK 依赖 `geometry_msgs` 等 ROS 系统包，不能只运行 Conda Python：

```
source /opt/ros/noetic/setup.bash
python -c "from kuavo_humanoid_sdk import KuavoSDK, KuavoRobot, KuavoRobotState, DexterousHand; import lerobot; print('SDK and LeRobot OK')"
```

如果 SDK 使用 `kuavo_humanoid_sdk/msg` 下的 ROS 生成消息，再执行：

```
source /opt/ros/noetic/setup.bash
python - <<'PY'
import sysconfig
from pathlib import Path

site = Path(sysconfig.get_paths()["purelib"])
msg = site / "kuavo_humanoid_sdk" / "msg"
assert (msg / "kuavo_msgs/msg/_sensorsData.py").is_file()
(site / "kuavo_sdk_messages.pth").write_text("kuavo_humanoid_sdk/msg\n")
print("SDK message files OK")
PY

python -c "from kuavo_humanoid_sdk.msg.kuavo_msgs.msg import sensorsData; print('ROS messages OK')"
```

###### 4. 打包 Conda 环境

```
conda-pack -n "$SOURCE_ENV" -o "$ENV_ARCHIVE"
ls -lh "$ENV_ARCHIVE"
```

这里不使用 `--ignore-editable-packages`，因为前一步已经确认没有 editable 包。

###### 5. 准备 Docker 构建目录

构建目录应在项目目录之外：

```
export DOCKER_CONTEXT_DIR="/home/zhangyutao/yuto/codes/work/docker"  # "/填写/Docker构建目录"
mkdir -p "$DOCKER_CONTEXT_DIR/LeTools-Learning"

rsync -aL \
  --exclude='.git' \
  --exclude='/myenv/' \
  --exclude='/log/' \
  --exclude='/build/' \
  --exclude='/dist/' \
  --exclude='/*.tar' \
  --exclude='/*.tar.gz' \
  "$PROJECT_DIR/" "$DOCKER_CONTEXT_DIR/LeTools-Learning/"

cp "$ENV_ARCHIVE" "$DOCKER_CONTEXT_DIR/myenv.tar.gz"
```

目录结构：

```
Docker构建目录/
├── Dockerfile
├── .dockerignore
├── myenv.tar.gz
└── LeTools-Learning/
    ├── configs/
    ├── kuavo_deploy/
    ├── outputs/
    └── third_party/
```

SDK 已经在 Conda 环境包中，不需要再复制整个 `opensource/control` 仓库。

###### 6. 修改模型路径

编辑构建副本中的配置：

```
nano "$DOCKER_CONTEXT_DIR/LeTools-Learning/configs/deploy/deploy.yaml"
```

把已有的 `pretrained_path` 改成相对于项目根目录的路径：

```
inference:
  policy_type: act
  pretrained_path: outputs/train/你的训练目录/checkpoints/你的步数/pretrained_model
```

不要填写打包机器上的绝对路径。容器内项目根目录固定为 `/root/letools-learning`。

###### 7. 编写 Dockerfile

在 `$DOCKER_CONTEXT_DIR/Dockerfile` 中写入：

```
FROM ros:noetic-ros-core-focal AS builder
WORKDIR /root/letools-learning

COPY myenv.tar.gz /tmp/myenv.tar.gz
RUN mkdir -p myenv \
    && tar -xzf /tmp/myenv.tar.gz -C myenv \
    && /bin/bash -c 'source myenv/bin/activate && conda-unpack'

FROM ros:noetic-ros-core-focal
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-noetic-cv-bridge \
    ros-noetic-apriltag-ros \
    libportaudio2 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root/letools-learning
COPY --from=builder /root/letools-learning/myenv ./myenv
COPY LeTools-Learning/ .

ENV PATH="/root/letools-learning/myenv/bin:/opt/conda/bin:$PATH"
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV ROS_MASTER_URI=http://127.0.0.1:11311
ENV ROS_IP=127.0.0.1
ENV PYTHONPATH="/root/letools-learning"

RUN printf '%s\n' \
    'source /opt/ros/noetic/setup.bash' \
    'source /root/letools-learning/myenv/bin/activate' \
    'export ROS_MASTER_URI=http://127.0.0.1:11311' \
    'export ROS_IP=127.0.0.1' \
    'export PYTHONPATH=/root/letools-learning:${PYTHONPATH}' \
    > /etc/profile.d/letools.sh

# BASH_ENV also covers non-interactive `bash -c` and docker exec commands.
ENV BASH_ENV=/etc/profile.d/letools.sh

RUN /bin/bash -c 'source /opt/ros/noetic/setup.bash && \
    source /root/letools-learning/myenv/bin/activate && \
    cd /tmp && \
    python -c "from kuavo_humanoid_sdk import KuavoSDK, KuavoRobot, KuavoRobotState, DexterousHand; import lerobot; print(\"SDK OK\")"'

CMD ["bash"]
```

此 Dockerfile 不安装 pip 包、不使用 editable 安装，也不复制 SDK 源码仓库；它直接使用已打包的 Conda 环境。

###### 8. 编写 .dockerignore

在 `$DOCKER_CONTEXT_DIR/.dockerignore` 中写入：

```
**
!myenv.tar.gz
!LeTools-Learning/
!LeTools-Learning/**

LeTools-Learning/**/.git
LeTools-Learning/**/__pycache__
LeTools-Learning/myenv
LeTools-Learning/log
LeTools-Learning/build
LeTools-Learning/dist
LeTools-Learning/*.tar
LeTools-Learning/*.tar.gz
```

不要添加 `LeTools-Learning/outputs`，否则模型不会进入镜像。

###### 9. 构建、导出和加载

```
cd "$DOCKER_CONTEXT_DIR"
docker build -t letools_v0:latest .

# 检查环境、项目源码和平台配置
docker run --rm --gpus all --network host letools_v0:latest \
  bash -lc 'python - <<"PY"
import kuavo_humanoid_sdk
import lerobot
from kuavo_deploy.config import get_arm_joint_slice

print(kuavo_humanoid_sdk.__file__)
print(lerobot.__file__)
assert get_arm_joint_slice("5w")
print("platform config OK")
PY'

# 导出镜像
export IMAGE_TAR="$DOCKER_CONTEXT_DIR/letools_v0.tar" # "/填写/导出位置/letools_v0.tar"
docker save -o "$IMAGE_TAR" letools_v0:latest
ls -lh "$IMAGE_TAR"
```

另一台机器加载：

```
docker load -i "/填写/收到的文件位置/letools_v0.tar"
```

###### 10. 运行配置

确保宿主机已启动仿真器，并安装了 NVIDIA Container Toolkit：

```
docker run --rm -it --gpus all --network host letools_v0:latest
```

容器内执行：

```
cd /root/letools-learning
python kuavo_deploy/eval.py
```

选择配置 3。看到下面内容，说明环境、SDK 和模型已经加载：

```
Model loaded from /root/letools-learning/outputs/...
Model device: cuda
```

首次加载 ACT 模型时，torchvision 可能联网下载约 45 MB 的 ResNet18 权重；这是正常现象，需保证容器首次运行时可以联网。

如果随后出现：

```
service [/simulator/reset] unavailable
```

说明 ROS 仿真服务没有启动或网络配置不正确，需要先启动仿真器；这不是打包失败。

##### 使用 run_with_gpu.sh 启动镜像

把下面脚本保存为项目根目录的 `run_with_gpu.sh`，并确保 `letools_v0.tar` 与脚本在同一目录：

```
#!/usr/bin/env bash
set -Eeuo pipefail

IMAGE_NAME="letools_v0"
CONTAINER_NAME="letools_v0"
IMAGE_TAR="${IMAGE_NAME}.tar"

if [ "$(docker ps -aq -f name=${CONTAINER_NAME})" ]; then
    echo "Container exists. Removing..."
    docker rm -f "${CONTAINER_NAME}"
fi

EXISTING_IMAGE=$(docker images -q "$IMAGE_NAME")
if [ "$EXISTING_IMAGE" ]; then
    echo "Image $IMAGE_NAME already exists. Removing..."
    docker rmi -f "$IMAGE_NAME"
fi

if [ -f "$IMAGE_TAR" ]; then
    echo "Loading image from $IMAGE_TAR..."
    docker load -i "$IMAGE_TAR"
else
    echo "Error: $IMAGE_TAR not found!"
    exit 1
fi

DOCKER_COMMON_ARGS=(
    --gpus all
    --net=host
    -e ROS_MASTER_URI=http://127.0.0.1:11311
    -e ROS_IP=127.0.0.1
    --name "${CONTAINER_NAME}"
)

if [[ -t 0 && -t 1 ]]; then
    docker run "${DOCKER_COMMON_ARGS[@]}" -it "${IMAGE_NAME}" bash
else
    # OpenLET/eval has no TTY; keep the container alive for docker exec.
    docker run -d "${DOCKER_COMMON_ARGS[@]}" "${IMAGE_NAME}" tail -f /dev/null
    echo "Container ${CONTAINER_NAME} started in background."
fi
```

运行：

```
cd "/填写/run_with_gpu.sh所在目录"
bash run_with_gpu.sh
```

如果 ROS master 在其他机器，请将脚本中的 `ROS_MASTER_URI` 改成实际地址，并确保容器可以访问该地址。

按照赛事提交文件名要求重命名导出的镜像。跟正确的 `run_with_gpu.sh` 打包成一个高压缩率的压缩包，按照赛事要求，重命名压缩包后方可提交至比赛官网。评测结果和排行榜将在比赛官网公布。

### 赛事数据

##### rosbag 话题说明

##### `/cam_h/color/image_raw/compressed` 头部相机图像

1. 功能描述：用于发布头部相机的压缩彩色图像数据。
2. 消息类型：`sensor_msgs/CompressedImage`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - format (string)：图像编码格式
    - data (uint8[])：JPEG 压缩图像数据

##### `/cam_l/color/image_raw/compressed` 左侧相机图像

1. 功能描述：用于发布左侧相机的压缩彩色图像数据。
2. 消息类型：`sensor_msgs/CompressedImage`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - format (string)：图像编码格式
    - data (uint8[])：JPEG 压缩图像数据

##### `/cam_r/color/image_raw/compressed` 右侧相机图像

1. 功能描述：用于发布右侧相机的压缩彩色图像数据。
2. 消息类型：`sensor_msgs/CompressedImage`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - format (string)：图像编码格式
    - data (uint8[])：JPEG 压缩图像数据

##### `/joint_cmd` 关节控制指令

1. 功能描述：用于发布机器人 20 个关节的位置、速度、力矩及控制参数。
2. 消息类型：`kuavo_msgs/jointCmd`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - joint_q (float64[])：关节位置
    - joint_v (float64[])：关节速度
    - tau (float64[])：关节力矩
    - tau_max (float64[])：最大力矩
    - tau_ratio (float64[])：力矩比例
    - joint_kp (float64[])：位置控制增益
    - joint_kd (float64[])：速度控制增益
    - control_modes (int32[])：关节控制模式

##### `/kuavo_arm_traj_synced` 同步机械臂关节状态

1. 功能描述：用于发布同步后的机械臂关节名称和位置数据。
2. 消息类型：`sensor_msgs/JointState`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - name (string[])：关节名称
    - position (float64[])：关节位置
    - velocity (float64[])：关节速度，本包为空
    - effort (float64[])：关节力或力矩，本包为空

##### `/sensors_data_raw` 原始传感器数据

1. 功能描述：用于发布机器人关节、IMU、末端执行器和力/力矩传感器数据。
2. 消息类型：`kuavo_msgs/sensorsData`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - sensor_time (time)：传感器时间
    - joint_data (kuavo_msgs/jointData)：关节数据（joint_q、joint_v、joint_vd、joint_torque）
    - imu_data (kuavo_msgs/imuData)：IMU 数据（gyro、acc、free_acc、quat）
    - end_effector_data (kuavo_msgs/endEffectorData)：末端执行器数据
    - FTsensor_data (kuavo_msgs/FTsensorData)：力/力矩传感器数据（Fx、Fy、Fz、Mx、My、Mz）

##### `/kuavo_arm_traj` 机械臂轨迹数据

1. 功能描述：用于发布机械臂关节轨迹或位置目标。
2. 消息类型：`sensor_msgs/JointState`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - name (string[])：关节名称
    - position (float64[])：关节位置
    - velocity (float64[])：关节速度，本包为空
    - effort (float64[])：关节力或力矩，本包为空

##### `/sg100_hand_state` 灵巧手状态

1. 功能描述：用于发布 SG100 左右灵巧手的连接状态、错误码、关节位置、速度、电流和控制模式。
2. 消息类型：`kuavo_msgs/SG100HandState`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - left_hand_connected / right_hand_connected (bool)：左右手连接状态
    - left_error_code / right_error_code (uint8)：左右手错误码
    - left_hand_positions / velocities / currents (float32[])：左手位置、速度、电流
    - right_hand_positions / velocities / currents (float32[])：右手位置、速度、电流
    - left_hand_currents_d / left_hand_modes、right_hand_currents_d / right_hand_modes：期望电流和控制模式
    - left_frame_count / right_frame_count (uint32)：左右手帧计数

##### `/sg100_hand_command` 灵巧手控制指令

1. 功能描述：用于发布 SG100 左右灵巧手的位置、速度、控制模式和控制参数。
2. 消息类型：`kuavo_msgs/SG100HandCommand`
3. 消息字段：
    - header (std_msgs/Header)：消息头
    - control_mode (int8)：控制模式
    - left_hand_positions / right_hand_positions (float32[])：左右手位置指令
    - left_hand_velocities / right_hand_velocities (float32[])：左右手速度指令
    - left_enable_mask / right_enable_mask (uint16)：左右手使能掩码
    - left_hand_control_mode / right_hand_control_mode (int8[])：左右手关节控制模式
    - left_hand_kp、right_hand_kp / left_hand_kd、right_hand_kd：位置和速度增益
    - left_hand_torque_ff、right_hand_torque_ff：力矩前馈
    - left_hand_output_limit、right_hand_output_limit：输出限制

##### `/cmd_vel` 移动底盘速度指令

1. 功能描述：用于发布移动底盘的线速度和角速度。
2. 消息类型：`geometry_msgs/Twist`
3. 消息字段：
    - linear (geometry_msgs/Vector3)：线速度（x 前后、y 左右、z 垂直）
    - angular (geometry_msgs/Vector3)：角速度（x 绕 X、y 绕 Y、z 绕 Z）

##### `/tf` 动态坐标变换

1. 功能描述：用于发布机器人运行过程中的动态坐标系变换关系。
2. 消息类型：`tf2_msgs/TFMessage`
3. 消息字段：
    - transforms (geometry_msgs/TransformStamped[])：坐标变换数组（header、child_frame_id、transform）

##### `/tf_static` 静态坐标变换

1. 功能描述：用于发布机器人、相机、灵巧手、雷达和末端执行器之间的静态坐标变换关系。
2. 消息类型：`tf2_msgs/TFMessage`
3. 消息字段：
    - transforms (geometry_msgs/TransformStamped[])：静态坐标变换数组（header、child_frame_id、transform.translation、transform.rotation）

#### 数据集下载

前往 [数据集下载](https://ai.atomgit.com/OpenLET/Embodied-Data-Manipulation-Challenge/tree/main/sim)

#### LeRobot 数据目录结构说明

执行脚本后，会生成标准 LeRobot 格式数据集。目录结构如下：

```
lerobot/
├── data/
│   └── chunk-000/
│       └── file-000.parquet          # 机器人状态/动作等结构化数据
├── meta/
│   ├── episodes/
│   │   └── chunk-000/
│   │       └── file-000.parquet      # 每个 episode 的元信息（起止帧、长度等）
│   ├── info.json                     # 数据集整体信息（fps、shape、特征定义等）
│   ├── stats.json                    # 各字段的统计量（均值/方差/min/max）
│   └── tasks.parquet                 # 任务描述表
└── videos/
    ├── observation.images.head_cam_h/
    │   └── chunk-000/
    │       ├── file-000.mp4 ... file-016.mp4   # 头部相机视频，共 17 个分片
    ├── observation.images.wrist_cam_r/
    │   └── chunk-000/
    │       ├── file-000.mp4 ... file-015.mp4   # 腕部相机视频，共 16 个分片
```

#### info.json 数据特征说明

`info.json` 文件中记录了当前所有可用的数据特征的格式。主要可用特征如下：

```
{
    "codebase_version": "v3.0",
    "robot_type": "kuavo-5w",
    "total_episodes": 200,
    "total_frames": 264081,
    "total_tasks": 1,
    "chunks_size": 1000,
    "data_files_size_in_mb": 100,
    "video_files_size_in_mb": 200,
    "fps": 10,
    "splits": {
        "train": "0:200"
    },
    "data_path": "data/chunk-{chunk_index:03d}/file-{file_index:03d}.parquet",
    "video_path": "videos/{video_key}/chunk-{chunk_index:03d}/file-{file_index:03d}.mp4",
    "features": {
        "observation.state": {
            "dtype": "float32",
            "shape": [
                18
            ],
            "names": {
                "state_names": [
                    "zarm_r1_link",
                    "zarm_r2_link",
                    "zarm_r3_link",
                    "zarm_r4_link",
                    "zarm_r5_link",
                    "zarm_r6_link",
                    "zarm_r7_link",
                    "right_sg100_1",
                    "right_sg100_2",
                    "right_sg100_3",
                    "right_sg100_4",
                    "right_sg100_5",
                    "right_sg100_6",
                    "right_sg100_7",
                    "right_sg100_8",
                    "right_sg100_9",
                    "right_sg100_10",
                    "right_sg100_11"
                ]
            }
        },
        "action": {
            "dtype": "float32",
            "shape": [
                21
            ],
            "names": {
                "action_names": [
                    "zarm_r1_link",
                    "zarm_r2_link",
                    "zarm_r3_link",
                    "zarm_r4_link",
                    "zarm_r5_link",
                    "zarm_r6_link",
                    "zarm_r7_link",
                    "right_sg100_1",
                    "right_sg100_2",
                    "right_sg100_3",
                    "right_sg100_4",
                    "right_sg100_5",
                    "right_sg100_6",
                    "right_sg100_7",
                    "right_sg100_8",
                    "right_sg100_9",
                    "right_sg100_10",
                    "right_sg100_11",
                    "vx",
                    "vy",
                    "vyaw"
                ]
            }
        },
        "observation.images.head_cam_h": {
            "dtype": "video",
            "shape": [
                3,
                480,
                640
            ],
            "names": [
                "channels",
                "height",
                "width"
            ],
            "info": {
                "video.height": 480,
                "video.width": 640,
                "video.codec": "av1",
                "video.pix_fmt": "yuv420p",
                "video.is_depth_map": false,
                "video.fps": 10,
                "video.channels": 3,
                "has_audio": false
            }
        },
        "observation.images.wrist_cam_r": {
            "dtype": "video",
            "shape": [
                3,
                480,
                640
            ],
            "names": [
                "channels",
                "height",
                "width"
            ],
            "info": {
                "video.height": 480,
                "video.width": 640,
                "video.codec": "av1",
                "video.pix_fmt": "yuv420p",
                "video.is_depth_map": false,
                "video.fps": 10,
                "video.channels": 3,
                "has_audio": false
            }
        },
        "timestamp": {
            "dtype": "float32",
            "shape": [
                1
            ],
            "names": null
        },
        "frame_index": {
            "dtype": "int64",
            "shape": [
                1
            ],
            "names": null
        },
        "episode_index": {
            "dtype": "int64",
            "shape": [
                1
            ],
            "names": null
        },
        "index": {
            "dtype": "int64",
            "shape": [
                1
            ],
            "names": null
        },
        "task_index": {
            "dtype": "int64",
            "shape": [
                1
            ],
            "names": null
        }
    }
}
```

## 常见问题

**找不到数据或环境？** 先核对自己打开的是本届任务页、当前赛季和正确版本；旧手册的仓库、OSS 路径和密钥不适用于本届。

**本地有分，线上没有？** 本地分只用于调试。检查评测状态、提交赛项和运行日志；只有官方评测成功并复核后的成绩才进入榜单。

**能否用公开模型或自行采集的数据？** 允许不同任务采用不同方案；外部模型、数据及预训练资源的使用边界以正式参赛规则为准，提交时保留来源说明。

**能否只参加仿真赛？** 可以。冬季赛本身只设仿真；春季真机赛需达到解锁条件。

**真机赛怎么参加？** 真机赛计划于春季开放。队伍达到当期仿真解锁条件后，可选择预约地方训练场调试，也可直接准备正式提交。地方训练场帮助检查方案能否在机器人上运行，不产生正式成绩。正式评测在官方主场按统一规则执行，复核后上榜。具体预约城市、可用机时、安全要求和正式评测配额将在真机赛规则中公布。

### 补充常见问题

#### 仿真运行与显示

**Q：启动仿真时报 `xhost: unable to open display ":1"`，怎么办？**

A：`DISPLAY` 指向了不存在的图形桌面。先检查实际显示编号：

```
ls /tmp/.X11-unix/
```

输出 `X0` 就使用 `:0`，输出 `X1` 就使用 `:1`。这台服务器检查时只有 `X0`，应执行：

```
export DISPLAY=:0
./run-scene1.sh task
```

`export DISPLAY` 只是指定桌面地址，不会创建图形桌面。如果编号正确仍报错，需要检查访问权限。

#### Python / ROS 环境与导入

**Q：导入 SDK 时报 `No module named 'kuavo_msgs'`，怎么办？**

A：`kuavo_msgs` 是机器人工作空间编译生成的消息包。激活 Conda 或只加载系统 ROS，不会自动加载这个项目的消息包。

在同一个终端执行：

```
conda activate letools
source /opt/ros/noetic/setup.bash
source ~/kuavo-workspace/kuavo-ros-opensource/devel/setup.bash
```

然后重新运行导入检查。此次已验证加载工作空间后，消息包可以被找到。

**Q：运行 `eval.py` 报 `No module named 'kuavo_deploy.utils'`，为什么增加 `PYTHONPATH` 就好了？**

A：子脚本加载了 `site-packages` 中不完整的同名包。把项目根目录放在搜索路径前面，就能找到当前项目中的完整代码：

```
cd /home/leju_kuavo/yuto/LeTools-Learning
export PYTHONPATH="$PWD${PYTHONPATH:+:$PYTHONPATH}"
python kuavo_deploy/eval.py
```

`$PWD` 表示当前目录，后半部分保留已有路径，`export` 让子进程继承设置。这条命令不安装任何东西，通常只对当前终端及其子进程生效。

**Q：为什么日志输出到这里就不动了？我们如何修复的？**

A：已复现 ROS Noetic 的日志函数 `findCaller()` 在 Python 3.12 下进入死循环，导致 CPU 持续占用、日志停止更新。

已在项目的共享日志模块中加入兼容处理：

```
import sys

if sys.version_info >= (3, 12):
    ros_logging = sys.modules.get("rosgraph.roslogging")
    if ros_logging is not None:
        ros_logging.RospyLogger.findCaller = logging.Logger.findCaller
```

普通推理和自动评测都会加载该模块，因此都能生效。回归检查及两个入口的帮助命令已通过，没有修改系统 ROS 文件。

#### 部署、评测与失败判定

**Q：评测时报 `action shape must be 18`，原因是什么？**

A：模型输出 21 维动作，但部署环境只接受 18 维。训练数据中的动作由以下部分组成：

```
右臂关节 7 维 + SG100 右手 11 维 + 底盘速度 3 维 = 21 维
```

部署配置关闭了底盘控制，应将配置改为：

```
env:
  5w_base_move: true
```

这会同时启用模型对底盘的控制，应先在仿真中验证，不能随意截掉最后三个动作值。

**Q：模型正常推理后，为什么 Episode 1 仍是 Fail？失败标准是什么？**

A：评测端只有收到 `/simulator/success=True` 才判为成功。执行完推理步骤，不等于完成任务。

当前 Task 3 的成功条件是全部满足：

| 条件 | 判据 |
| --- | --- |
| 三个圆环均被抬起 | 每个圆环高度曾达到 `z ≥ 0.72 m` |
| 三个圆环均放到目标桌 | 每个圆环位置曾进入 `x∈[0.42,0.82]`、`y∈[0.49,1.21]`、`z∈[0.80,0.90]` 米 |
| 底盘到达目标区域三次 | 进入 `x∈[-0.30,0.20]`、`y∈[0.95,1.35]` 米的区域至少三次；持续停留不会重复计数 |

这轮配置最多执行 200 步、频率为 10 Hz，约有 20 秒执行时间。日志执行到 `Step 199` 后仍未收到成功信号，因此判为 Fail。

这里的 `return code: 0` 是代码自定义的任务失败结果。具体哪项条件未满足，需要结合录像和仿真端评分记录判断。

#### 打包与 Docker

**Q：`conda-pack` 提示 Conda 管理的文件被删除或覆盖，怎么办？**

A：通常是 pip 覆盖了 Conda 管理的包，使安装内容与 Conda 记录不一致。

此次后续检查时，当前 `letools` 的文件检查已经通过，但没有执行实际压缩。先确认变量：

```
echo "$SOURCE_ENV"
echo "$ENV_ARCHIVE"
```

确认目标确实是 `letools`、输出路径正确后，重新执行：

```
conda-pack -n letools -o "$ENV_ARCHIVE"
```

如果仍报错，应核对实际包版本和 Conda 记录，再处理冲突，不应直接跳过文件检查。

**Q：宿主机能导入 SDK，为什么 Docker 构建仍报缺少 `kuavo_msgs`？**

A：Conda 打包不会包含环境目录外的 ROS 工作空间文件。已确认 `myenv.tar.gz` 中没有 `kuavo_msgs` 和 `ocs2_msgs`，Dockerfile 也没有单独复制它们。

可以在构建目录准备消息包：

```
cd ~/yuto/docker
mkdir -p LeTools-Learning/ros_msgs

cp -a ~/kuavo-workspace/kuavo-ros-opensource/devel/lib/python3/dist-packages/{kuavo_msgs,ocs2_msgs} \
  LeTools-Learning/ros_msgs/
```

将 Dockerfile 的搜索路径改为：

```
ENV PYTHONPATH="/root/letools-learning:/root/letools-learning/ros_msgs"
```

现有的项目复制指令会把消息包带入镜像，再重新构建：

```
docker build -t letools_v0:latest .
```

这是针对消息包缺失的处理办法；此次没有代为修改 Dockerfile 或重建镜像，`cv_bridge` 的兼容性仍需单独验证。

#### 从本地源码重新安装 Kuavo SDK

**Q：如何从本地源码重新安装 Kuavo SDK，并避免改动已有依赖？**

A：先激活目标环境，再执行：

```
conda activate letools

KUAVO_HUMANOID_SDK_VERSION=1.3.3 python -m pip install \
  --no-deps --no-build-isolation --force-reinstall \
  "/home/leju_kuavo/kuavo-workspace/kuavo-ros-opensource/src/kuavo_humanoid_sdk"
```

这条命令从机器人工作空间的本地源码安装 SDK，各参数含义如下：

- `KUAVO_HUMANOID_SDK_VERSION=1.3.3`：向安装脚本传入版本号。
- `--no-deps`：不安装或升级依赖，保留现有依赖版本。
- `--no-build-isolation`：使用当前环境的构建工具，不创建临时构建环境。
- `--force-reinstall`：即使已安装相同版本，也重新安装。

`python -m pip` 确保安装到当前 Python 对应的环境。**这条命令只重装 SDK，不会自动带入工作空间生成的 `kuavo_msgs`、`ocs2_msgs`，使用时仍需加载对应 ROS 工作空间。**

### 提交前作品自检脚本

本脚本用于检查比赛作品 ZIP 是否能正常解压、加载镜像、启动容器和进入评测程序。检测通过只表示提交包在本机具备可运行条件，不替代官方评测，最终成绩以比赛官网评测结果为准。

#### 使用说明

1. **准备电脑** 使用已安装 Python 3、Docker、NVIDIA 驱动和 NVIDIA Container Toolkit 的 Linux 电脑。
2. **把两个文件放在同一个文件夹**

   例如：

   ```
   作品检测/
   ├── check_submission.py
   └── submission.zip
   ```

   `check_submission.py` 是检测脚本，`submission.zip` 是待检测的作品。
3. **在这个文件夹打开终端** 打开文件夹，在空白处点击鼠标右键，选择“在终端中打开”。
4. **输入检测命令，按回车** `python3 check_submission.py submission.zip` 如果作品叫 `我的作品.zip`，就输入： `python3 check_submission.py "我的作品.zip"` 文件名包含空格时，也要用英文双引号括起来。
5. **等待并查看结果** 镜像文件较大时，解压和加载需要一些时间，终端可能暂时没有新输出。启动脚本执行后，镜像加载和容器启动最多等待 **10 分钟**。 检测结束后，脚本会尝试清理测试容器，加载的镜像会保留。请使用专门的测试电脑，避免作品启动脚本影响已有的同名容器。运行结果示例见官网手册。
    - 各项均显示“通过：……”：本次检测通过。
    - 出现“未通过：……”：检测失败，根据后面的原因处理。
    - 检测结束、重新出现可以输入命令的提示符：程序已经退出。

检测结束后，脚本会尝试清理测试容器，加载的镜像会保留。请使用专门的测试电脑，避免作品启动脚本影响已有的同名容器。

#### 检测脚本

将以下内容保存为 `check_submission.py`，与待检测 ZIP 放在同一目录：

```
#!/usr/bin/env python3
"""Check an OpenLET submission on a Linux machine with Docker and NVIDIA GPU."""
import argparse
import os
import pty
import re
import select
import signal
import subprocess
import sys
import tempfile
import time
import zipfile
from pathlib import Path

def run(*args, **kwargs):
    return subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, **kwargs)

def check_zip(archive, destination):
    with zipfile.ZipFile(archive) as z:
        entries = z.infolist()
        names = [item.filename for item in entries]
        if (len(entries) != 2 or any(item.is_dir() or '/' in item.filename or '\\' in item.filename for item in entries)
                or len(set(names)) != 2 or 'run_with_gpu.sh' not in names):
            raise ValueError('ZIP 根目录必须只有一个 .tar 文件和 run_with_gpu.sh')
        tar = next((name for name in names if name.endswith('.tar')), None)
        if not tar:
            raise ValueError('未找到 .tar 镜像文件')
        z.extractall(destination)  # Reading all bytes verifies the ZIP CRC.
        return tar

def docker(*args, **kwargs):
    result = run('docker', *args, **kwargs)
    if result.returncode:
        raise RuntimeError(result.stdout.strip() or 'docker 命令失败')
    return result.stdout

def container_ids():
    return set(docker('ps', '-aq', '--no-trunc').split())

def eval_check(container):
    # Keep stdin open while eval.py runs its interactive controller.
    # Bash loads the image's BASH_ENV (ROS and Python environment).
    proc = subprocess.Popen(['docker', 'exec', '-i', container,
                             'bash', '-c', 'python kuavo_deploy/eval.py'],
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            start_new_session=True)
    output = bytearray()
    try:
        proc.stdin.write(b'3\n')
        proc.stdin.flush()
        deadline = time.monotonic() + 20
        launched_at = None
        while time.monotonic() < deadline:
            ready, _, _ = select.select([proc.stdout], [], [], 0.2)
            if ready:
                chunk = os.read(proc.stdout.fileno(), 65536)
                if chunk:
                    output.extend(chunk)
            text = output.decode('utf-8', errors='replace')
            if re.search(r'Traceback \(most recent call last\)|\b\w*(?:Error|Exception)\b|\b(?:FATAL|failed)\b|报错|错误|异常|失败', text, re.I):
                raise RuntimeError('评测入口输出错误：\n' + text[-4000:])
            if '任务已启动' in text and launched_at is None:
                launched_at = time.monotonic()
            if proc.poll() is not None:
                raise RuntimeError('评测入口提前退出：\n' + text[-4000:])
            if launched_at is not None and time.monotonic() - launched_at >= 5:
                break
        else:
            raise RuntimeError('未在 20 秒内看到自动评测任务启动：\n' + output.decode('utf-8', errors='replace')[-4000:])
        print('通过：评测入口选择 3 后启动，观察 5 秒未输出错误')
    finally:
        if proc.poll() is None:
            proc.terminate()
            try:
                proc.wait(timeout=3)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()

def main():
    parser = argparse.ArgumentParser(description='检查 OpenLET 提交 ZIP（需 Linux、Docker 和 NVIDIA GPU）')
    parser.add_argument('zip', type=Path, help='选手提交的 ZIP 文件')
    args = parser.parse_args()
    before = set()
    started = None
    events = None
    created = set()
    try:
        with tempfile.TemporaryDirectory(prefix='openlet-check-') as tmp:
            tar = check_zip(args.zip.resolve(), tmp)
            print('通过：ZIP 完整，根目录包含两个要求的文件', flush=True)
            script = Path(tmp, 'run_with_gpu.sh')
            syntax = run('bash', '-n', str(script))
            if syntax.returncode:
                raise RuntimeError('启动脚本语法错误：\n' + syntax.stdout)
            print('通过：启动脚本 Bash 语法', flush=True)
            before = container_ids()
            loaded = docker('load', '-i', str(Path(tmp, tar)))
            refs = re.findall(r'^Loaded image(?: ID)?:\s*(.+)$', loaded, re.M)
            if not refs:
                raise RuntimeError('镜像已加载但无法识别镜像名称或 ID：\n' + loaded)
            image_ids = {docker('image', 'inspect', '--format', '{{.Id}}', ref.strip()).strip() for ref in refs}
            print('通过：TAR 镜像可以加载', flush=True)
            # The submitted launcher may remain attached to an interactive container.
            with tempfile.TemporaryFile() as launcher_log, tempfile.TemporaryFile(mode='w+') as event_log:
                events = subprocess.Popen(['docker', 'events', '--filter', 'type=image', '--filter', 'event=load', '--format', '{{.Actor.ID}}'], stdout=event_log, stderr=subprocess.DEVNULL, start_new_session=True)
                time.sleep(0.5)
                master, slave = pty.openpty()
                try:
                    started = subprocess.Popen(['bash', str(script)], cwd=tmp, stdin=slave,
                                               stdout=slave, stderr=slave, start_new_session=True)
                finally:
                    os.close(slave)
                deadline = time.monotonic() + 600
                candidates = []
                loaded_by_script = set()
                while time.monotonic() < deadline:
                    if select.select([master], [], [], 0)[0]:
                        try:
                            launcher_log.write(os.read(master, 65536))
                        except OSError:
                            pass
                    new_ids = container_ids() - before
                    candidates = []
                    for cid in new_ids:
                        info = docker('inspect', '--format', '{{.State.Running}} {{.Image}}', cid).split()
                        if len(info) == 2 and info[0] == 'true' and info[1] in image_ids:
                            candidates.append(cid)
                    if candidates:
                        created.update(candidates)
                        event_log.flush()
                        event_log.seek(0)
                        loaded_by_script = set(event_log.read().splitlines())
                        if loaded_by_script & image_ids:
                            break
                    if started.poll() is not None and started.returncode != 0:
                        break
                    time.sleep(0.5)
                if len(candidates) != 1 or not loaded_by_script.intersection(image_ids):
                    launcher_log.seek(0)
                    log = launcher_log.read().decode('utf-8', errors='replace')
                    raise RuntimeError('启动脚本未启动唯一的提交镜像容器：\n' + log[-4000:])
                container = candidates[0]
                env = docker('inspect', '--format', '{{range .Config.Env}}{{println .}}{{end}}', container).splitlines()
                if 'ROS_MASTER_URI=http://127.0.0.1:11311' not in env or 'ROS_IP=127.0.0.1' not in env:
                    raise RuntimeError('容器的 ROS_MASTER_URI 或 ROS_IP 不符合要求')
                print('通过：启动脚本启动了提交镜像，容器 ROS 环境变量正确', flush=True)
                try:
                    eval_check(container)
                finally:
                    os.close(master)
        return 0
    except (OSError, ValueError, RuntimeError, zipfile.BadZipFile, subprocess.SubprocessError) as exc:
        print(f'未通过：{exc}', file=sys.stderr)
        return 1
    finally:
        if started and started.poll() is None:
            os.killpg(started.pid, signal.SIGTERM)
            try:
                started.wait(timeout=3)
            except subprocess.TimeoutExpired:
                os.killpg(started.pid, signal.SIGKILL)
                started.wait()
        if events and events.poll() is None:
            events.terminate()
            events.wait(timeout=3)
        if created:
            result = run('docker', 'rm', '-f', *created)
            if result.returncode:
                print('提示：无法自动清理检测容器，请手动检查。', file=sys.stderr)

if __name__ == '__main__':
    sys.exit(main())
```

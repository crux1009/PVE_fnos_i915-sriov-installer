# PVE_fnos_i915-sriov-installer

飞牛 fnOS 上使用的 **i915 SR-IOV DKMS 驱动安装器 FPK**。基于上游 [strongtz/i915-sriov-dkms](https://github.com/strongtz/i915-sriov-dkms) 打包，在目标机上通过 DKMS 现场编译内核模块。

## 当前版本

- 安装器 / 上游源码版本：`2026.11.26`
- 已验证环境：飞牛 `fnOS 1.2.1202`，内核 `6.18.18.c1274-trim`，Intel N100（Alder Lake-N）
- 上游支持内核：`6.18 / 6.19 / 7.0 ~ 7.3`
- 成品文件：`i915-sriov-installer.fpk`（约 3.7 MB）

### 2026.11.26 相对旧版的变化

- 同步上游 `2026.11.26`：修复 7.3.6 编译错误、Gen12 SR-IOV PF/VF 切换损坏
- 增强 kernel headers 探测：兼容飞牛自定义内核后缀（`-trim`），失败时输出诊断信息
- 构建前清理 `/usr/src/i915-sriov-dkms-2026.11.26` 并校验 `dkms.conf` 版本
- GRUB 参数补齐 `intel_iommu=on`、`i915.max_vfs=7`，并用标记文件记录，卸载时可精确回滚
- 补齐升级路径：`upgrade_init` / `upgrade_callback` 与全新安装执行相同检查和配置，覆盖升级不会漏掉参数
- 编译失败时把 `make.log` 尾部写入安装日志

## 仓库内容

| 路径 | 说明 |
| --- | --- |
| `i915-sriov-installer.fpk` | 当前版本（2026.11.26）成品 FPK |
| `archive/i915-sriov-installer-2026.11.05.fpk` | 保留的旧版（2026.11.05）FPK |
| `installer/` | FPK 源工程：`manifest`、`cmd/`、`config/`、`wizard/`、图标 |
| `scripts/build.sh` | 从上游源码重建 FPK 的脚本 |

上游 DKMS 源码**不入库**（GPL-2.0，约 3.6 MB），构建时由脚本从 GitHub 下载；fnpack 为飞牛官方打包工具，也不随仓库分发。

## 下载

两个版本的 FPK 都在仓库的 [Releases](../../releases) 页面提供：

- `2026.11.26`：当前版本，对应根目录 `i915-sriov-installer.fpk`
- `2026.11.05`：旧版备份，对应 `archive/i915-sriov-installer-2026.11.05.fpk`

如果升级后遇到问题，可用旧版 FPK 回退（同样在飞牛应用中心手动安装后再重启）。

## 安装方法

1. 飞牛 Web → 应用中心 → 手动安装 / 本地安装 FPK → 选择 `i915-sriov-installer.fpk`。
2. 如旧版状态卡在 `upgrading`（上次安装失败常见），先重启 NAS 或在应用中心取消残留任务，再安装。
3. 安装前确认 headers 可用：`/lib/modules/$(uname -r)/build` 存在，或已安装当前内核对应的 headers 包。
4. 安装完成后重启系统。

重启后验证：

```bash
lsmod | grep -E 'i915|xe'
ls -l /dev/dri/
cat /sys/module/i915/parameters/enable_guc
dkms status i915-sriov-dkms
```

> 注意：本包负责客户机/系统内的驱动。**SR-IOV 的 VF 创建通常还需要在 PVE 宿主机侧配置**。启用 Secure Boot 时需要先为模块签名，否则重启后可能无法加载。

## 安装脚本做了什么

- `install_init` / `upgrade_init`：检查 root、内核版本、apt 依赖与 kernel headers；卸载旧版 DKMS
- `install_callback` / `upgrade_callback`：解压源码 → `dkms add/build/install` → 配置 `blacklist xe`、`i915.enable_guc=3`、`intel_iommu=on`、`i915.max_vfs=7` → 更新 GRUB/initramfs
- `uninstall_init`：卸载全部已装 DKMS 版本，清理 modprobe 配置，按标记文件回滚 GRUB 参数
- `main`：向应用中心提供 `start/stop/status` 状态接口

## 从源码重建

需要本机有 `curl`、`tar` 和飞牛的 `fnpack`（加入 PATH）：

```bash
./scripts/build.sh
```

脚本会下载上游 `2026.11.26` 源码，去掉 GitHub 顶层目录后重新打成 `installer/app/bin/i915-sriov-dkms-2026.11.26.tar.gz`，再调用 `fnpack build -d installer`，生成的 FPK 位于仓库根目录。

## 许可

- 本仓库的打包脚本与文档采用 [MIT License](LICENSE)。
- 上游 [strongtz/i915-sriov-dkms](https://github.com/strongtz/i915-sriov-dkms) 采用 GPL-2.0，源码未包含在本仓库，请从其上游获取并遵守对应许可证。
- `fnpack` 是飞牛应用打包工具，请通过官方渠道获取。

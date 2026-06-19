# 小米10 (umi) 自编译内核 + SukiSU 指南

## 前提条件

- GitHub 账号
- 设备：小米10 (umi)
- 系统：MIUI Android 12 或 13
- 已解锁 Bootloader
- 已安装 TWRP 或其他自定义 Recovery

---

## 操作步骤

### 第一步：创建 GitHub 仓库

1. 登录 GitHub，点击右上角 **+** → **New repository**
2. 仓库名填写：`kernel_umi_sukisu`（或任意名称）
3. 选择 **Private**（私有，避免暴露配置）
4. 点击 **Create repository**

### 第二步：上传文件到仓库

将本项目 `kernel_build/` 目录下的文件上传到你的 GitHub 仓库，保持以下结构：

```
你的仓库/
├── .github/
│   └── workflows/
│       └── build_kernel.yml    # GitHub Actions 编译配置
└── anykernel.sh                # AnyKernel3 刷入脚本
```

**上传方法（命令行）：**

```bash
git clone https://github.com/你的用户名/kernel_umi_sukisu.git
cd kernel_umi_sukisu
# 把 kernel_build 目录下的文件复制进来
cp -r path/to/kernel_build/.github .
cp path/to/kernel_build/anykernel.sh .
git add .
git commit -m "Add kernel build workflow"
git push
```

**或者通过网页上传：**
直接在 GitHub 网页上传这两个文件（注意 `.github/workflows/` 的目录层级）。

### 第三步：运行编译

1. 进入你的 GitHub 仓库页面
2. 点击顶部 **Actions** 标签
3. 左侧找到 **Build Kernel for Xiaomi 10 (umi) with SukiSU**
4. 点击右侧 **Run workflow**
5. 确认/修改参数：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| KERNEL_REPO | `https://github.com/MiCode/Xiaomi_Kernel_OpenSource` | 小米官方内核源码 |
| KERNEL_BRANCH | `umi-s-oss` | umi 的 Android 12(S) 分支 |
| SUKISU_BRANCH | `main` | SukiSU 最新主分支 |
| DEFCONFIG | `vendor/umi_user_defconfig` | umi 的内核配置文件 |
| CLANG_VERSION | `r530567` | Clang 编译器版本 |

6. 点击绿色 **Run workflow** 按钮

### 第四步：获取编译产物

1. 等待编译完成（约 30-60 分钟）
2. 编译成功后，进入该 workflow 运行记录
3. 在页面底部 **Artifacts** 部分下载 `Kernel_MIUI_umi_SukiSU_XXXXXX.zip`
4. 或者在 **Releases** 页面下载（如果编译成功会自动创建 Release）

### 第五步：刷入内核

1. 将下载的 zip 文件传输到手机存储
2. 重启到 Recovery (TWRP)
3. 选择 **Install** → 选择 zip 文件 → 滑动刷入
4. 刷入完成后重启系统

### 第六步：安装 SukiSU 管理器

1. 重启后在浏览器打开：https://github.com/pzqqt/SukiSU-Ultra/releases
2. 下载最新版管理器 APK 安装
3. 打开管理器，确认版本匹配、Root 正常工作

---

## 常见问题

### Q: defconfig 找不到怎么办？

小米内核源码中 umi 的 defconfig 可能有以下几种命名：
- `vendor/umi_user_defconfig`
- `umi_user_defconfig`
- `vendor/kona-perf_defconfig`（通用骁龙865）

如果编译报错找不到 defconfig，查看报错日志中列出的可用 defconfig 列表，修改参数重新运行。

### Q: KERNEL_BRANCH 选什么？

| 分支名 | 对应系统 |
|--------|---------|
| `umi-s-oss` | Android 12 (S) |
| `umi-t-oss` | Android 13 (T)（如果存在） |
| `umi-r-oss` | Android 11 (R) |

去 https://github.com/MiCode/Xiaomi_Kernel_OpenSource 查看实际存在的分支。

### Q: 编译失败怎么办？

1. 查看 Actions 运行日志，找到报错信息
2. 常见原因：
   - Clang 版本不兼容 → 尝试换其他版本
   - 源码分支不存在 → 去小米仓库确认分支名
   - SukiSU 与内核版本不兼容 → 检查 SukiSU 要求的最低内核版本

### Q: 刷入后无法开机？

1. 进入 Recovery，刷入之前的内核备份或完整 ROM
2. 可能是 DTB 不匹配，尝试编辑 anykernel.sh 注释掉 dtb 相关行
3. 确认你的 MIUI 版本与选择的内核分支对应

### Q: SukiSU 管理器仍显示版本不对？

确保管理器版本与你编译时使用的 SukiSU 分支一致。编译日志中会显示集成的 KSU 版本号，对照下载对应的管理器版本。

---

## 进阶：自定义内核配置

如果需要额外的内核功能（如 BBR 网络优化、IO 调度器等），可以在 workflow 的 **Configure kernel with SukiSU support** 步骤中添加更多 CONFIG 选项：

```bash
echo "CONFIG_TCP_CONG_BBR=y" >> arch/arm64/configs/${{ github.event.inputs.DEFCONFIG }}
echo "CONFIG_NET_SCH_FQ=y" >> arch/arm64/configs/${{ github.event.inputs.DEFCONFIG }}
```

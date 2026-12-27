> [1.2.0 室內外畫面與限制](field12.md) · [1.1.0 光學比較](optics.md)。以下保留 1.0.0 紀錄。

# PROJECT ECHO 1.0.0 開發報告

**Calder Freight · 雨後貨運站**　ap2332 與 Codex 共同製作。本版是可編輯、可離線探索的第一人稱 Demo。遊戲含 AI 生成的程式、建模、音效和文件。場內沒有 NPC、敵人、戰鬥 AI、射擊或傷害系統。

## 開始探索

- 下載 [GitHub 發行版](https://github.com/ap2332/Project_Echo/releases/tag/v1.0.0) 中的 Windows 或 Linux x86-64 遊戲。解壓縮後預留 230 MB。Windows 執行 `Play.cmd`，Linux 執行 `sh Play.sh`。首次啟動會在本機組合資料檔。
- 工作區專案位於 `/workspace/Project_Echo`。直接匯出檔位於 `exports/Project_Echo_Demo/Windows` 與 `Linux`。工作區 ZIP 已含完整 PCK，在同一資料夾開啟 `Project_Echo.exe` 或 `./Project_Echo.x86_64`。GitHub 的原始碼 ZIP 包含可編輯專案，匯出檔另供下載。
- 使用 Godot 4.8 stable 匯入 `project.godot`，完成匯入後按 F5。選 **Start Demo**。可編輯場景為 `scenes/world/calder.tscn`。[重建與測試步驟](../docs/BUILD.md)
- WASD 移動、滑鼠轉向、Shift 跑、Ctrl 蹲、Alt 慢走、空白鍵跳、Q/E 探身。F 開門、切換電路或查看物件，T 切換手電筒。滑鼠右鍵瞄準，G 查看裝備，X 切換，H 放低。V 切換鏡頭，F3 效能資訊，F12 截圖，Esc 暫停。
- 測試截圖在 [screenshots](../screenshots/)。玩家的 F12 影像和設定存入 Godot 的 `user://` 目錄。

## 場景與畫面

**PASS**　Godot 4.8.stable.official.6b1d9928d，Vulkan Forward+，Jolt Physics，沒有安裝外掛。實作使用 GDScript、Godot Shader、Python 3.12 與 Blender 4.3.2。沒有採用實驗性渲染專案。

**PASS**　場地 120 × 100 公尺，含兩層 32 × 22 公尺行政樓、連廊、42 × 30 公尺倉庫、裝卸區、警衛室與停車場。共 1,425 個道具實例，分成 84 個批次，另有 1,127 個靜態碰撞形狀與 248 個遮蔽體。24 扇互動門、28 個開關或檢視點、80 盞場景聚光燈、1 個方向光與 1 支手電筒。數量為場景總數，非單幀同時顯示量。

**PASS**　75 個場景材質資源，另有模型內嵌材質。採用 Poly Haven 的 22 組紋理、14 個 glTF 模型和 4K 陰天 HDRI。自製建築、設備與雙手模型的來源保留在 `source_assets/` 和 `tools/`。場景以公尺為單位，生成種子為 4803。[美術與授權清單](asset_manifest.json)

**PASS**　以 Embreex 離線追蹤三輪漫反射，取樣 48、24、24 次，將間接天光寫入 2048² 圖集，透過 LightmapGIData 與 UV2 供 56 個靜態網格使用。採用 AgX 色調映射，並依品質設定切換 SSAO、SSIL、螢幕空間反射、7 個反射探針和 3 個局部霧體。固定曝光可避免自動測光在配電室過度提亮。[渲染設定](rendering_configuration.json)

**PARTIAL**　造型、光照與反射仍有可見簡化。用虛構訓練器和讀取器展示手持操作，沒有真實機械模擬。腳步涵蓋七種表面，有環境聲、開關聲、區域混響和六條音訊匯流排。測試機缺少實體音響，無法驗收空間定位。[目視檢查](visual_quality_report.md)

## 驗證結果

| 項目 | 狀態 | 實際結果 |
| --- | --- | --- |
| 重新開啟與載入 | PASS | 乾淨副本重新匯入並啟動。最終掃描載入 485 個資源，含 37 支 GDScript、6 個著色器及 5 個場景。 |
| 玩家與動線 | PASS | 44 項操作與 57 項路線檢查通過。自動控制器走過 591.47 公尺，抵達 35／35 個測點。 |
| 裝備、互動及介面 | PASS | 15 項裝備檢查、17 項整合檢查通過，涵蓋持握、貼牆、門、照明、主選單、暫停、設定與恢復。 |
| 鏡頭與室內外畫面 | PASS | 實際檢視 12 組 1920 × 1080 的 Clean 和 Bodycam 截圖，含停車場、樓梯、倉庫及手電筒。 |
| 示範影片 | PASS | Godot Movie Maker 以固定時間步進驅動實際玩家控制器，六段 1280 × 720 畫面共 724 幀。播放時間 30.17 秒，含環境聲。24 FPS 是影片播放速率。[下載 MP4](../screenshots/Walkthrough.mp4) |
| 連續執行 | PASS | 以 Low 在 12 處連續繪製 600.13 秒，共 881 幀，測試期間沒有引擎錯誤。 |
| 960 × 540 畫質重測 | PASS | 以固定曝光重拍 Low、Medium、High，另以獨立程序重拍 Ultra。四張均已目視檢查。 |
| 1080p 切換至 Ultra | FAIL | 連續升級畫質時超出 8 GiB 上限，程序遭系統終止。 |
| Linux 匯出與啟動 | PASS | 匯出、解壓、資料檔比對及無畫面啟動。圖形測試使用同版引擎直接執行專案。 |
| Windows | PARTIAL | 已匯出 x86-64、驗證 ZIP 與 PCK，缺少 Windows 執行環境。 |
| 4K、實體 GPU 與 HDR | SKIPPED | 受記憶體和顯示裝置限制。 |

## 效能解讀

**PARTIAL**　Debian 13，Xeon Platinum 8573C，CPU 配額兩核心，8 GiB 容器。無實體 GPU。以 Mesa llvmpipe 軟體 Vulkan 執行 960 × 540、Low、50% 渲染比例，測試時開啟自動曝光。每 50 秒切換測點。以實際牆鐘時間計算，含切換停頓。平均 **1.47 FPS**、每幀 **681.19 ms**、最慢 1% 幀的平均耗時換算 **0.145 FPS**。每幀平均 1,384 次繪製呼叫、1,554 個可見物件。

程序 CPU 平均 161.87%（單核心為 100%），程序 RSS 峰值 3.26 GiB，系統已用記憶體峰值 4.06 GiB。GPU 使用率與獨立顯示記憶體皆為 unavailable。軟體渲染未達 60 FPS，無法由此推算獨立顯示卡表現。[原始取樣](stability_samples.json) · [測量摘要](benchmark_report.json)

已修正批次變換遺失、匯出貼圖參照、室內預設曝光與固定時間步進測試過早退出造成的音訊資源警告。[剩餘限制](known_issues.md) · [測試總表](test_report.json)

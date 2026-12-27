# PROJECT ECHO 1.2.0 ｜ 光線、材質與鏡頭

## 修正方案與驗收方式

依據試玩回饋和室內外參考圖，本輪先處理光源方向，再檢查鏡頭和表面。保留 Calder Freight 的物流中心配置與非戰鬥探索玩法。

| 優先順序 | 這一版的調整 | 看圖時要確認的細節 |
|---|---|---|
| 1 光照與曝光 | 重算三輪間接光，調低天空背景亮度，加強斜射日光，壓低鋼梁反光。走廊燈下的補光跟著電路切換。 | 在倉庫看屋架下緣和採光口，樓梯看踏面與立面的明暗。暗處應能辨別動線。 |
| 2 鏡頭成像 | 依離畫面中心的距離調整清晰度與色差，亮部增加光暈。保留轉向模糊與自動曝光開關。 | 窗框靠邊才出現色散。中心的標示、貨架輪廓應可辨認。 |
| 3 材質 | 混凝土加入垂直水痕、掉漆和地面擦痕，木棧板調整倒角與板間距。 | 看窗邊牆、回收區棧板和木作櫃台的側光。 |
| 4 使用痕跡 | 增設包裝工作區、碎木條、管線與南側植被。 | 道具集中在作業區，通道維持暢通。 |

## 同機位比較

點開圖片可查看原始 PNG。每格數據依序為灰階 P5–P95、接近全黑的比例（≤3）、接近全白的比例（≥252）。使用 Pillow L 轉換整張 8 位元影像。暗角和前景也會影響數字。回饋中的 62–165 和 28–220 取自不同影片，只供參考，不作跨場景驗收門檻。

| 機位 | 關閉鏡頭效果 | 隨身攝影機 |
|---|---|---|
| 02 Exterior | [![02_Exterior_Clean](../screenshots/field12/02_Exterior_Clean.png)](../screenshots/field12/02_Exterior_Clean.png)<br>78–237 / 0.0% / 0.0% | [![02_Exterior_Bodycam](../screenshots/field12/02_Exterior_Bodycam.png)](../screenshots/field12/02_Exterior_Bodycam.png)<br>52–250 / 0.0% / 4.4% |
| 05 Office | [![05_Office_Clean](../screenshots/field12/05_Office_Clean.png)](../screenshots/field12/05_Office_Clean.png)<br>51–195 / 0.0% / 0.0% | [![05_Office_Bodycam](../screenshots/field12/05_Office_Bodycam.png)](../screenshots/field12/05_Office_Bodycam.png)<br>33–205 / 0.0% / 0.1% |
| 07 Stairwell | [![07_Stairwell_Clean](../screenshots/field12/07_Stairwell_Clean.png)](../screenshots/field12/07_Stairwell_Clean.png)<br>44–177 / 0.0% / 0.0% | [![07_Stairwell_Bodycam](../screenshots/field12/07_Stairwell_Bodycam.png)](../screenshots/field12/07_Stairwell_Bodycam.png)<br>26–203 / 0.1% / 1.9% |
| 10 Warehouse Interior | [![10_Warehouse_Interior_Clean](../screenshots/field12/10_Warehouse_Interior_Clean.png)](../screenshots/field12/10_Warehouse_Interior_Clean.png)<br>61–212 / 0.0% / 0.0% | [![10_Warehouse_Interior_Bodycam](../screenshots/field12/10_Warehouse_Interior_Bodycam.png)](../screenshots/field12/10_Warehouse_Interior_Bodycam.png)<br>44–185 / 0.0% / 0.1% |
| 15 Exit | [![15_Exit_Clean](../screenshots/field12/15_Exit_Clean.png)](../screenshots/field12/15_Exit_Clean.png)<br>49–215 / 0.0% / 0.0% | [![15_Exit_Bodycam](../screenshots/field12/15_Exit_Bodycam.png)](../screenshots/field12/15_Exit_Bodycam.png)<br>31–234 / 0.0% / 0.6% |
| 18 Plaster | [![18_Plaster_Clean](../screenshots/field12/18_Plaster_Clean.png)](../screenshots/field12/18_Plaster_Clean.png)<br>34–155 / 0.0% / 0.0% | [![18_Plaster_Bodycam](../screenshots/field12/18_Plaster_Bodycam.png)](../screenshots/field12/18_Plaster_Bodycam.png)<br>24–149 / 0.0% / 0.1% |
| 23 Returns | [![23_Returns_Clean](../screenshots/field12/23_Returns_Clean.png)](../screenshots/field12/23_Returns_Clean.png)<br>64–163 / 0.0% / 0.0% | [![23_Returns_Bodycam](../screenshots/field12/23_Returns_Bodycam.png)](../screenshots/field12/23_Returns_Bodycam.png)<br>42–155 / 0.0% / 0.0% |
| 24 South | [![24_South_Clean](../screenshots/field12/24_South_Clean.png)](../screenshots/field12/24_South_Clean.png)<br>72–240 / 0.0% / 0.5% | [![24_South_Bodycam](../screenshots/field12/24_South_Bodycam.png)](../screenshots/field12/24_South_Bodycam.png)<br>55–229 / 0.0% / 1.1% |
| 25 Receiving | [![25_Receiving_Clean](../screenshots/field12/25_Receiving_Clean.png)](../screenshots/field12/25_Receiving_Clean.png)<br>57–198 / 0.0% / 0.6% | [![25_Receiving_Bodycam](../screenshots/field12/25_Receiving_Bodycam.png)](../screenshots/field12/25_Receiving_Bodycam.png)<br>41–208 / 0.0% / 0.4% |
| 26 Sidings | [![26_Sidings_Clean](../screenshots/field12/26_Sidings_Clean.png)](../screenshots/field12/26_Sidings_Clean.png)<br>48–239 / 0.0% / 0.0% | [![26_Sidings_Bodycam](../screenshots/field12/26_Sidings_Bodycam.png)](../screenshots/field12/26_Sidings_Bodycam.png)<br>37–246 / 0.0% / 3.0% |
| 27 Repack | [![27_Repack_Clean](../screenshots/field12/27_Repack_Clean.png)](../screenshots/field12/27_Repack_Clean.png)<br>58–160 / 0.0% / 0.0% | [![27_Repack_Bodycam](../screenshots/field12/27_Repack_Bodycam.png)](../screenshots/field12/27_Repack_Bodycam.png)<br>36–135 / 0.0% / 0.0% |
| 28 Counter | [![28_Counter_Clean](../screenshots/field12/28_Counter_Clean.png)](../screenshots/field12/28_Counter_Clean.png)<br>58–151 / 0.0% / 0.0% | [![28_Counter_Bodycam](../screenshots/field12/28_Counter_Bodycam.png)](../screenshots/field12/28_Counter_Bodycam.png)<br>37–144 / 0.0% / 0.0% |
| 29 OfficeWindow | [![29_OfficeWindow_Clean](../screenshots/field12/29_OfficeWindow_Clean.png)](../screenshots/field12/29_OfficeWindow_Clean.png)<br>38–201 / 0.0% / 0.0% | [![29_OfficeWindow_Bodycam](../screenshots/field12/29_OfficeWindow_Bodycam.png)](../screenshots/field12/29_OfficeWindow_Bodycam.png)<br>26–195 / 0.1% / 0.9% |

## 測試範圍

使用 [Godot 4.8 擷取腳本](../tests/field12.gd)，Linux Vulkan Forward+ 軟體渲染，1280 × 720，垂直視角 66°。以 Low 為基礎，渲染比例 100%，FXAA、SSAO、陰影設定 1。24 至 29 號機位顯示手持裝備。兩欄都固定曝光，以便單獨判讀鏡頭效果。遊戲預設會依天空可見度調整曝光。

這些靜態圖無法驗證轉身動態模糊、步態或曝光過渡。下一輪應以同一路線連續錄下穿越門口及快速轉身，檢查亮度跳動和拖影。本頁靜態圖保留自 1.2.0 首次發布，更新後的模型請看 [18 秒示範影片](../screenshots/Walkthrough.mp4)。未測 Windows 啟動、實體顯示卡幀率或 Ultra 記憶體峰值。

## 判讀

07 號樓梯的踏面和立面可分辨，29 號窗外仍能看到樹影。10 號倉庫中央屋架清楚，但地面缺少參考圖中邊界鮮明的日照區。28 號工具牆的排列仍過度規整，遠景樹冠輪廓也較單一。下一輪優先檢查採光口遮擋與太陽角度，並讓工具缺位和局部磨耗對應實際使用位置。

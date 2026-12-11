# 正式營運設定

## 管理員
使用測試站會員中心以自己的 Email 註冊、確認信箱。由擁有者明確確認帳號後在 Supabase Auth app_metadata 指定 site_role=admin，再登出登入並啟用 TOTP MFA。禁止自動將第一個註冊者升為管理員。

## OAuth 與 Email
Google Cloud Console: https://console.cloud.google.com/apis/credentials 。建立 Web OAuth Client，授權來源為正式網址與固定測試分支網址。Callback: https://xgjhuknpakhnsyzqzkbi.supabase.co/auth/v1/callback 。Client ID/secret 僅在 Supabase Google Provider 設定頁填寫，不貼在聊天或公開程式碼。設定 Supabase URL Configuration 中精確允許的正式與測試網址；開通後 Vercel 設 NEXT_PUBLIC_GOOGLE_AUTH_ENABLED=true 再部署。正式 Email 需自訂 SMTP（Supabase 預設限制）。

## 贊助與商業影片
先向歐付寶或綠界確認「自願補貼網站營運」用途可承作，完成本人或商號 KYC、帳戶驗證及收款核准。僅使用供應商核准可自訂金額的 HTTPS 付款頁，設定 NEXT_PUBLIC_SUPPORT_CHECKOUT_URL。本站不收集卡號、不自行確認收款。贊助非慈善募款，不承諾抵稅。
商業合作頁 /sponsor：會員驗證後可提交意願，管理員後台管理；尚無已成交廣告商。取得正式非政治商業合作及影音播放授權，才可設定 NEXT_PUBLIC_SPONSOR_VIDEO_URL 與 NEXT_PUBLIC_SPONSOR_NAME。不要使用一般 AdSense 鼓勵觀看以支持網站，不自動計費，不提供保證曝光。

## 每日新聞與政見
ChatGPT 已建立每日查核任務，僅將來源核對後的中性事件草稿寫入私人審核區；每次新增上限20。首次定時運行後核對是否能使用已連接 Supabase。不得自動公開。政見進度由管理員核對官方原始文件後新增，保留日期、來源、理由及歷程，不做人物評分。尚需逐筆補充完整資料。

## 排序
依本站收錄的政治人物紀錄數量排序，不是官方黨員數、支持度或評價；同數量依登記編號，無黨籍及待核對另列末尾。

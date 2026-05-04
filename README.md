# gongwu-progress-safe

這是去識別化的 demo 副本，內含的公司、人員、案件、課程與連結皆為示範資料。

## 分享方式

這份版本已經支援「純靜態」模式：

- 沒有 Cloudflare / D1 後端時，首頁會自動讀取 `demo-data.json`
- 新增、編輯、刪除與部分設定會改存到瀏覽器 `localStorage`
- 因此可直接部署到一般靜態主機後分享網址

## 可直接部署的內容

- `index.html`: 主頁，已支援 demo fallback
- `demo-data.json`: 分享版預設資料
- `bootstrap.sql`: 若未來要接回 D1，可用來建立完整 demo 資料庫

## 建議部署平台

- Vercel 靜態部署
- Netlify 靜態部署
- GitHub Pages
- Cloudflare Pages

部署時直接以此資料夾作為網站根目錄即可。

## GitHub Pages

最簡單的公開方式是建立一個全新 GitHub repo，然後把這個資料夾內容推上去。

建議流程：

1. 在 GitHub 建立新的空 repo
2. 把此資料夾內容上傳到新 repo 根目錄
3. 到 GitHub repo 的 `Settings` → `Pages`
4. Source 選 `Deploy from a branch`
5. Branch 選 `main`，資料夾選 `/ (root)`
6. 儲存後等待 GitHub Pages 產生網址

這份版本已包含 `.nojekyll`，可直接用於 GitHub Pages。

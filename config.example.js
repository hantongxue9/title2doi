// title2doi 前端配置模板。
// Pages 部署：workflow 直接生成此文件（不含任何 key）。
// 内网部署：Flask 动态返回 /config.js（含 serverProxy: true，key 在服务端）。
// 本地纯前端开发：复制此文件为 config.js，可填入自己的 key（勿提交）。
// 用户也可在页面「高级设置」中覆盖这些配置。
window.T2D_CONFIG = {
  apiBase: 'https://api.deepseek.com/v1/chat/completions',
  apiKey: '',
  model: 'deepseek-v4-flash'
};

const { defineConfig } = require('@vue/cli-service')
module.exports = defineConfig({
  publicPath: process.env.NODE_ENV === 'production' ? '/production-sub-path/' : '/',

  outputDir: 'dist',

  transpileDependencies: true,

  devServer: {
    open: true,
    host: '0.0.0.0',
    port: 8080,
    hot: true,
    proxy: {
      '/api': {
        target: 'http://localhost:4000',
        changeOrigin: true,
        pathRewrite: {'^/api': ''},
      },
    },
  }
})

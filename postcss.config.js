module.exports = {
  plugins: [
    require('autoprefixer')({
      grid: true,
      flexbox: 'no-2009'
    }),
    require('cssnano')({
      preset: ['default', {
        discardComments: {
          removeAll: true
        },
        normalizeWhitespace: false
      }]
    })
  ]
};

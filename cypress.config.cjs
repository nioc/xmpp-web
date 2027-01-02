const { defineConfig } = require('cypress')
const { WebSocketServer } = require('ws')

let wss = null
let activeSocket = null

module.exports = defineConfig({
  e2e: {
    testIsolation: false,
    specPattern: 'cypress/e2e/*.js',
    allowCypressEnv: false,
    setupNodeEvents(on, config) {
      on('task', {
        startXmppServer({ jidLocal, jidDomain }) {
          if (wss) wss.close()
          wss = new WebSocketServer({ port: 5281, path: '/xmpp-websocket' })
          wss.on('connection', (socket) => {
            // console.debug('loading mocked WS')
            activeSocket = socket
            require('./cypress/support/mock-socket')(socket, { jidLocal, jidDomain })
          })
          return null
        },
        xmppEmit(xml) {
          if (activeSocket && activeSocket.readyState === 1) {
            // console.debug('xmppEmit', xml)
            activeSocket.send(xml)
          }
          return null
        },
      })
      return require('@cypress/code-coverage/task')(on, config)
    },
  },
})

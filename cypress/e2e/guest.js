/// <reference types="cypress" />
/* eslint-disable no-undef */

import { MockServer } from '../support/mock-socket'
import { WebSocket } from 'mock-socket'

const url = 'wss://chat.domain-web.ltd/xmpp-websocket'
const jidLocal = 'guest'
const jidDomain = 'anon.domain-xmpp.ltd'

const config = {
  name: 'XMPP web',
  transports: {
    websocket: url,
  },
  hasGuestAccess: true,
  hasRegisteredAccess: false,
  anonymousHost: jidDomain,
  isTransportsUserAllowed: false,
  hasHttpAutoDiscovery: false,
  resource: 'Web XMPP',
  defaultDomain: 'domain-xmpp.ltd',
  defaultMuc: null,
  isStylingDisabled: false,
  hasSendingEnterKey: false,
  connectTimeout: 5000,
  pinnedMucs: [],
  logoUrl: '',
  sso: {
    endpoint: false,
    jidHeader: 'jid',
    passwordHeader: 'password',
  },
  guestDescription: '',
}

const onBeforeLoad = (win) => {
  cy.stub(win, 'WebSocket').callsFake(url => {
    return new WebSocket(url)
  }).as('WebSocket')
}

describe('XMPP Web for guest users', () => {
  before(() => {
    cy.clearAllCookies()
      .clearAllLocalStorage()
      .clearAllSessionStorage()
    cy.intercept('GET', '**/local.js', {
      body: `var config = ${JSON.stringify(config)}`,
    })
    cy.visit('/', {
      onBeforeLoad,
      onLoad: () => {
        MockServer({ url, jidLocal, jidDomain, requireAnonymous: true })
      },
    })
  })

  it('logs in with SASL ANONYMOUS and opens the rooms page', () => {
    cy.get('input[name="nick"]').type('guestuser')
    cy.get('button[type="submit"]').should('be.enabled').click()
    cy.hash().should('eq', '#/guest/rooms')
    cy.get('.message-body.has-text-danger').should('not.exist')
  })
})

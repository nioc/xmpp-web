#!/bin/sh

set -e

update_localjs() {

  localjs=/usr/share/nginx/html/local.js
  tmpjs=/tmp/local.js

  if [ ! -w $localjs ]; then
    echo "local.js file is not writable"
    exit 1
  fi

  echo -n "update local.js with environment variables... "

  cp "$localjs" "$tmpjs"

  if [ "$APP_NAME" != "" ]; then
    sed -i -r "s|name: 'XMPP web'|name: '$APP_NAME'|g" $tmpjs
  fi

  sed -i -r "s|websocket: 'wss://chat.domain-web.ltd/xmpp-websocket'|websocket: '$APP_WS'|g" $tmpjs

  if [ "$APP_REGISTERED_ACCESS" != "1" ]; then
    sed -i -r "s|hasRegisteredAccess: true|hasRegisteredAccess: false|g" $tmpjs
  fi

  if [ "$APP_GUEST_ACCESS" != "1" ]; then
    sed -i -r "s|hasGuestAccess: true|hasGuestAccess: false|g" $tmpjs
  fi

  if [ "$XMPP_ANON_HOST" != "" ]; then
    sed -i -r "s|anonymousHost: null|anonymousHost: '$XMPP_ANON_HOST'|g" $tmpjs
  fi

  if [ "$APP_IS_TRANSPORTS_USER_ALLOWED" != "0" ]; then
    sed -i -r "s|isTransportsUserAllowed: false|isTransportsUserAllowed: true|g" $tmpjs
  fi

  if [ "$APP_HTTP_AUTODISCOVERY" != "0" ]; then
    sed -i -r "s|hasHttpAutoDiscovery: false|hasHttpAutoDiscovery: true|g" $tmpjs
  fi

  if [ "$APP_RESOURCE" != "" ]; then
    sed -i -r "s|resource: 'Web XMPP'|resource: '$APP_RESOURCE'|g" $tmpjs
  fi

  sed -i -r "s|defaultDomain: 'domain-xmpp.ltd'|defaultDomain: '$APP_DEFAULT_DOMAIN'|g" $tmpjs

  if [ "$APP_DEFAULT_MUC" != "" ]; then
    sed -i -r "s|defaultMuc: null|defaultMuc: '$APP_DEFAULT_MUC'|g" $tmpjs
  fi

  if [ "$APP_IS_STYLING_DISABLED" != "0" ]; then
    sed -i -r "s|isStylingDisabled: false|isStylingDisabled: true|g" $tmpjs
  fi

  if [ "$APP_HAS_SENDING_ENTER_KEY" != "0" ]; then
    sed -i -r "s|hasSendingEnterKey: false|hasSendingEnterKey: true|g" $tmpjs
  fi

  if [ "$APP_PINNED_MUCS" != "" ]; then
    sed -i -r "s|pinnedMucs: \[\]|pinnedMucs: $APP_PINNED_MUCS|g" $tmpjs
  fi

  if [ "$APP_LOGO_URL" != "" ]; then
    sed -i -r "s|logoUrl: ''|logoUrl: '$APP_LOGO_URL'|g" $tmpjs
  fi

  if [ "$APP_GUEST_DESCRIPTION" != "" ]; then
    sed -i -r "s|guestDescription: ''|guestDescription: '$APP_GUEST_DESCRIPTION'|g" $tmpjs
  fi

  if [ "$XMPP_CONNECT_TIMEOUT" != "" ]; then
    sed -i -r "s|connectTimeout: 5000|connectTimeout: $XMPP_CONNECT_TIMEOUT|g" $tmpjs
  fi

  if [ "$APP_SSO_ENDPOINT" != "" ]; then
    sed -i -r "s|endpoint: false|endpoint: '$APP_SSO_ENDPOINT'|g" $tmpjs
  fi

  if [ "$APP_SSO_JID_HEADER" != "" ]; then
    sed -i -r "s|jidHeader: 'jid'|jidHeader: '$APP_SSO_JID_HEADER'|g" $tmpjs
  fi

  if [ "$APP_SSO_PASSWORD_HEADER" != "" ]; then
    sed -i -r "s|passwordHeader: 'password'|passwordHeader: '$APP_SSO_PASSWORD_HEADER'|g" $tmpjs
  fi

  cat "$tmpjs" > "$localjs"
  rm -f "$tmpjs"

  echo "done"
}

update_localjs

exit 0
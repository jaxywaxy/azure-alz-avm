targetScope = 'tenant'

@description('Root management group prefix')
param prefix string = 'mg'

var mgPlatformName     = '${prefix}-platform'
var mgLandingZonesName = '${prefix}-landingzones'

resource mgPlatform 'Microsoft.Management/managementGroups@2021-04-01' = {
  name: mgPlatformName
  properties: {
    displayName: 'Platform'
  }
}

resource mgLandingZones 'Microsoft.Management/managementGroups@2021-04-01' = {
  name: mgLandingZonesName
  properties: {
    displayName: 'Landing Zones'
  }
}

resource subMove 'Microsoft.Management/managementGroups/subscriptions@2021-04-01' = {
  name: '${mgLandingZonesName}/${subscription().subscriptionId}'
  properties: {
    displayName: subscription().displayName
  }
}

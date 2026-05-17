targetScope = 'subscription'

@description('Location for platform resources')
@minLength(1)
param location string = 'australiaeast'

@description('Prefix for platform resource groups')
@minLength(1)
param prefix string = 'rg'

var rgIdentityName     = '${prefix}-identity'
var rgConnectivityName = '${prefix}-connectivity'
var rgManagementName   = '${prefix}-management'
var rgSecurityName     = '${prefix}-security'

//
// Resource Groups
//
resource rgIdentity 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgIdentityName
  location: location
}

resource rgConnectivity 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgConnectivityName
  location: location
}

resource rgManagement 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgManagementName
  location: location
}

resource rgSecurity 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgSecurityName
  location: location
}

//
// Hub VNet (AVM) — MUST be resourceGroup scope
//
module hubVnet 'br/public:avm/res/network/virtual-network:0.9.0' = {
  name: 'hub-vnet'
  scope: resourceGroup(rgConnectivityName)
  dependsOn: [
    rgConnectivity
  ]
  params: {
    name: 'vnet-hub'
    location: location
    addressPrefixes: [
      '10.0.0.0/16'
    ]
    subnets: [
      {
        name: 'AzureFirewallSubnet'
        addressPrefix: '10.0.1.0/24'
      }
      {
        name: 'AzureBastionSubnet'
        addressPrefix: '10.0.2.0/24'
      }
      {
        name: 'snet-identity'
        addressPrefix: '10.0.3.0/24'
      }
    ]
  }
}

//
// Log Analytics Workspace (native)
//
module law './modules/law.bicep' = {
  name: 'law-platform'
  scope: resourceGroup(rgManagementName)
  dependsOn: [
    rgManagement
  ]
  params: {
    location: location
    name: 'law-platform'
  }
}

//
// User Assigned Identity (native)
//
module uai './modules/uai.bicep' = {
  name: 'uai-platform'
  scope: resourceGroup(rgIdentityName)
  dependsOn: [
    rgIdentity
  ]
  params: {
    location: location
    name: 'uai-platform'
  }
}

//
// Key Vault (native)
//
module keyVault './modules/keyvault.bicep' = {
  name: 'kv-platform'
  scope: resourceGroup(rgManagementName)
  dependsOn: [
    rgManagement
  ]
  params: {
    location: location
    name: 'kv-${uniqueString(subscription().id)}'
  }
}

targetScope = 'subscription'

@description('Environment name (dev/test/prod)')
@allowed([
  'dev'
  'test'
  'prod'
])
param environment string

@description('Location for the landing zone')
@minLength(1)
param location string

@description('Resource group name for the landing zone')
@minLength(1)
param rgName string

@description('Deploy resource group if it does not exist')
param deployResourceGroup bool = true

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = if (deployResourceGroup) {
  name: rgName
  location: location
  tags: {
    env: environment
    role: 'landingzone'
  }
}

// Storage account (published AVM module)
module storage 'br/public:avm/res/storage/storage-account:0.32.0' = {
  name: 'st-${environment}'
  scope: resourceGroup(rgName)
  params: {
    name: 'st${environment}${uniqueString(rgName)}'
    location: location
  }
}

// Define the networking logic in variables first
var vnetAddressPrefix = environment == 'dev' ? '10.1.0.0/16' : (environment == 'test' ? '10.2.0.0/16' : '10.3.0.0/16')
var defaultSubnetPrefix = environment == 'dev' ? '10.1.1.0/24' : (environment == 'test' ? '10.2.1.0/24' : '10.3.1.0/24')

module spokeVnet 'br/public:avm/res/network/virtual-network:0.5.1' = {
  name: 'vnet-${environment}'
  scope: resourceGroup(rgName)
  params: {
    name: 'vnet-${environment}'
    location: location
    addressPrefixes: [
      vnetAddressPrefix
    ]
    subnets: [
      {
        name: 'default'
        addressPrefix: defaultSubnetPrefix
      }
    ]
  }
}

// 2. Peering: Spoke to Hub
module vnetPeeringToHub 'br/public:avm/res/network/virtual-network/virtual-network-peering:0.1.0' = {
  name: 'peer-${environment}-to-hub'
  scope: resourceGroup(rgName)
  params: {
    // AVM requires the NAME of the local VNet, not the ID
    localVnetName: spokeVnet.outputs.name 
    remoteVirtualNetworkResourceId: subscriptionResourceId('Microsoft.Network/virtualNetworks', 'rg-connectivity', 'vnet-hub')
    allowForwardedTraffic: true
    allowGatewayTransit: false
  }
}

// 3. Peering: Hub to Spoke
module vnetPeeringFromHub 'br/public:avm/res/network/virtual-network/virtual-network-peering:0.1.0' = {
  name: 'peer-hub-to-${environment}'
  // Note: This must be scoped to the Hub's Resource Group
  scope: resourceGroup('rg-connectivity') 
  params: {
    localVnetName: 'vnet-hub'
    remoteVirtualNetworkResourceId: spokeVnet.outputs.resourceId
    allowForwardedTraffic: true
    useRemoteGateways: false
  }
}

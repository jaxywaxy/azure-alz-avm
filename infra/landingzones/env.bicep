targetScope = 'subscription'

@description('Environment name (dev/test/prod)')
param environment string

@description('Location')
param location string

@description('Resource group name')
param rgName string

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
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
    resourceGroupName: rgName
  }
}

// Spoke VNet (published AVM module)
module spokeVnet 'br/public:avm/res/network/virtual-network:0.9.0' = {
  name: 'vnet-${environment}'
  scope: resourceGroup(rgName)
  params: {
    name: 'vnet-${environment}'
    location: location
    resourceGroupName: rgName
    addressPrefixes: [
      environment == 'dev'  ? '10.1.0.0/16' :
      environment == 'test' ? '10.2.0.0/16' :
                              '10.3.0.0/16'
    ]
    subnets: [
      {
        name: 'default'
        addressPrefix: environment == 'dev'  ? '10.1.1.0/24' :
                        environment == 'test' ? '10.2.1.0/24' :
                                                '10.3.1.0/24'
      }
    ]
  }
}

// Spoke → Hub peering
module vnetPeeringToHub 'br/public:avm/res/network/virtual-network/virtual-network-peering:0.1.0' = {
  name: 'peer-${environment}-to-hub'
  scope: resourceGroup(rgName)
  params: {
    name: 'peer-${environment}-to-hub'
    resourceGroupName: rgName
    localVnetName: 'vnet-${environment}'
    remoteVirtualNetworkResourceId: subscriptionResourceId(
      'Microsoft.Network/virtualNetworks',
      'rg-connectivity',
      'vnet-hub'
    )
    allowForwardedTraffic: true
    allowGatewayTransit: false
  }
}

// Hub → Spoke peering
module vnetPeeringFromHub 'br/public:avm/res/network/virtual-network/virtual-network-peering:0.1.0' = {
  name: 'peer-hub-to-${environment}'
  scope: resourceGroup('rg-connectivity')
  params: {
    name: 'peer-hub-to-${environment}'
    localVnetName: 'vnet-hub'
    remoteVirtualNetworkResourceId: subscriptionResourceId(
      'Microsoft.Network/virtualNetworks',
      rgName,
      'vnet-${environment}'
    )
    allowForwardedTraffic: true
    useRemoteGateways: false
  }
}

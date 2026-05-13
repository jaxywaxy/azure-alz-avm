targetScope = 'subscription'

@description('Location for the test landing zone')
@minLength(1)
param location string = 'australiaeast'

@description('Resource group name for the test landing zone')
@minLength(1)
param rgName string = 'rg-app-test'

module env './env.bicep' = {
  name: 'test-env'
  params: {
    environment: 'test'
    location: location
    rgName: rgName
  }
}

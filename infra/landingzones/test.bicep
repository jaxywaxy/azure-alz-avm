targetScope = 'subscription'

param location string = 'australiaeast'
param rgName string = 'rg-app-test'

module env './env.bicep' = {
  name: 'test-env'
  params: {
    environment: 'test'
    location: location
    rgName: rgName
  }
}

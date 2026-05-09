targetScope = 'subscription'

param location string = 'australiaeast'
param rgName string = 'rg-app-dev'

module env './env.bicep' = {
  name: 'dev-env'
  params: {
    environment: 'dev'
    location: location
    rgName: rgName
  }
}

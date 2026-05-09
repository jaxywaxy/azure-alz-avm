targetScope = 'subscription'

param location string = 'australiaeast'
param rgName string = 'rg-app-prod'

module env './env.bicep' = {
  name: 'prod-env'
  params: {
    environment: 'prod'
    location: location
    rgName: rgName
  }
}

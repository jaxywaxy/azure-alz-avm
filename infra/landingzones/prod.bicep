targetScope = 'subscription'

@description('Location for the prod landing zone')
@minLength(1)
param location string = 'australiaeast'

@description('Resource group name for the prod landing zone')
@minLength(1)
param rgName string = 'rg-app-prod'

module env './env.bicep' = {
  name: 'prod-env'
  params: {
    environment: 'prod'
    location: location
    rgName: rgName
  }
}

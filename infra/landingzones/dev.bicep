targetScope = 'subscription'

@description('Location for the dev landing zone')
@minLength(1)
param location string = 'australiaeast'

@description('Resource group name for the dev landing zone')
@minLength(1)
param rgName string = 'rg-app-dev'

module env './env.bicep' = {
  name: 'dev-env'
  params: {
    environment: 'dev'
    location: location
    rgName: rgName
  }
}

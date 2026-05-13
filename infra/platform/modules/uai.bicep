targetScope = 'resourceGroup'

@description('Name of the Log Analytics workspace')
@minLength(1)
param name string

@description('Location of the workspace')
@minLength(1)
param location string

resource uai 'Microsoft.ManagedIdentity/userAssignedIdentities@2018-11-30' = {
  name: name
  location: location
}

output id string = uai.id
output clientId string = uai.properties.clientId
output principalId string = uai.properties.principalId

targetScope = 'resourceGroup'

@description('Name of the Log Analytics workspace')
param name string

@description('Location of the workspace')
param location string

resource law 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: name
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

output id string = law.id

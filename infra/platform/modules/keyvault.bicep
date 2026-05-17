targetScope = 'resourceGroup'

@description('Name of the Key Vault')
@minLength(3)
@maxLength(24)
param name string

@description('Location of the Key Vault')
@minLength(1)
param location string

@description('SKU of the Key Vault')
@allowed([
  'standard'
  'premium'
])
param sku string = 'standard'

@description('Enable purge protection')
param enablePurgeProtection bool = true

@description('Enable soft delete')
param enableSoftDelete bool = true

@description('Days until purge')
param softDeleteRetentionInDays int = 90

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: name
  location: location
  properties: {
    enabledForDeployment: true
    enabledForTemplateDeployment: true
    enabledForDiskEncryption: true
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: sku
    }
    accessPolicies: []
    enableSoftDelete: enableSoftDelete
    softDeleteRetentionInDays: softDeleteRetentionInDays
    enablePurgeProtection: enablePurgeProtection
  }
}

output id string = keyVault.id
output name string = keyVault.name

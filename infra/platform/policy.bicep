targetScope = 'managementGroup'

@description('Environment tag name')
@minLength(1)
param tagName string = 'env'

@description('Environment tag value')
@minLength(1)
param tagValue string = 'platform'

// Built-in policy: Enforce tag
resource tagPolicy 'Microsoft.Authorization/policyDefinitions@2021-06-01' existing = {
  name: 'a08ec900-254a-4c16-8c1a-7b3e3f3f6b9e' // Enforce tag and its value
}

resource tagAssignment 'Microsoft.Authorization/policyAssignments@2021-06-01' = {
  name: 'enforce-env-tag'
  properties: {
    displayName: 'Enforce env tag'
    policyDefinitionId: tagPolicy.id
    parameters: {
      tagName: {
        value: tagName
      }
      tagValue: {
        value: tagValue
      }
    }
  }
}

targetScope = 'subscription'

@description('Location for identity resources')
@minLength(1)
param location string

@description('Resource group name for identity resources')
param rgName string = 'rg-identity'

@description('Deploy resource group if it does not exist')
param deployResourceGroup bool = true

@description('Admin username for the domain controller VM')
param adminUsername string

@description('Admin password for the domain controller VM')
@secure()
param adminPassword string

@description('Active Directory domain name')
param domainName string = 'corp.local'

@description('VM size for the domain controller')
param vmSize string = 'Standard_D2s_v3'

@description('Hub VNet name in rg-connectivity for DNS private zone linking')
param hubVnetName string = 'vnet-hub'

@description('Resource group name for connectivity resources')
param connectivityRgName string = 'rg-connectivity'

// ── Resource Group ──────────────────────────────────────────────
resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = if (deployResourceGroup) {
  name: rgName
  location: location
  tags: {
    role: 'identity'
    managedBy: 'bicep'
  }
}

// ── Domain Controller VM ─────────────────────────────────────────
module dc01 'br/public:avm/res/compute/virtual-machine:0.10.1' = {
  name: 'vm-dc01'
  scope: resourceGroup(rgName)
  dependsOn: [ rg ]
  params: {
    name: 'vm-dc01'
    location: location
    zone: 0                          // 0 = no zone pinning
    encryptionAtHost: false
    adminUsername: adminUsername
    adminPassword: adminPassword
    vmSize: vmSize
    osType: 'Windows'
    imageReference: {
      publisher: 'MicrosoftWindowsServer'
      offer: 'WindowsServer'
      sku: '2022-datacenter-g2'
      version: 'latest'
    }
    osDisk: {
      diskSizeGB: 128                // required by this module version
      caching: 'ReadWrite'
      managedDisk: {
        storageAccountType: 'Premium_LRS'
      }
    }
    dataDisks: [
      {
        diskSizeGB: 32
        lun: 0
        caching: 'None'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
        }
      }
    ]
    nicConfigurations: [
      {
        nicSuffix: '-nic-01'
        deleteOption: 'Delete'
        ipConfigurations: [
          {
            name: 'ipconfig1'
            subnetResourceId: '/subscriptions/${subscription().subscriptionId}/resourceGroups/${connectivityRgName}/providers/Microsoft.Network/virtualNetworks/${hubVnetName}/subnets/snet-identity'
            privateIPAllocationMethod: 'Static'
            privateIPAddress: '10.0.3.4'
          }
        ]
      }
    ]
        // ── DSC Extension ── promotes VM to domain controller ────────
    extensionDSCConfig: {
      enabled: true
      settings: {
        wmfVersion: 'latest'
        configuration: {
          url: 'https://raw.githubusercontent.com/jaxywaxy/azure-alz-avm/main/infra/platform/identity/dsc/CreateADDS.ps1.zip'
          script: 'CreateADDS.ps1'
          function: 'CreateADDS'
        }
        configurationArguments: {
          domainName: domainName
        }
      }
      protectedSettings: {
        configurationArguments: {
          adminCreds: {
            userName: adminUsername
            password: adminPassword
          }
        }
      }
    }
    tags: {
      role: 'domain-controller'
    }
  }
}

// ── Private DNS Zone ─────────────────────────────────────────────
module privateDnsZone 'br/public:avm/res/network/private-dns-zone:0.7.0' = {
  name: 'dns-${replace(domainName, '.', '-')}'
  scope: resourceGroup(rgName)
  dependsOn: [ rg ]
  params: {
    name: domainName
    location: 'global'
    virtualNetworkLinks: [
      {
        virtualNetworkResourceId: '/subscriptions/${subscription().subscriptionId}/resourceGroups/${connectivityRgName}/providers/Microsoft.Network/virtualNetworks/${hubVnetName}'
        registrationEnabled: false
        name: 'link-to-hub'
      }
    ]
  }
}

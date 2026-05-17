configuration CreateADDS {
  param (
    [Parameter(Mandatory)] [string]     $domainName,
    [Parameter(Mandatory)] [PSCredential] $adminCreds
  )

  Import-DscResource -ModuleName PSDesiredStateConfiguration
  Import-DscResource -ModuleName ActiveDirectoryDsc
  Import-DscResource -ModuleName StorageDsc

  node localhost {

    # ── Disk initialisation ────────────────────────────────────────
    # Initialise the data disk (LUN 0) and format as F:\
    WaitForDisk DataDisk {
      DiskId           = 2        # LUN 0 = disk number 2 (0=OS, 1=temp)
      RetryIntervalSec = 10
      RetryCount       = 30
    }

    Disk FVolume {
      DiskId      = 2
      DriveLetter = 'F'
      FSLabel     = 'ADDS'
      DependsOn   = '[WaitForDisk]DataDisk'
    }

    # ── Windows Features ───────────────────────────────────────────
    WindowsFeature ADDS {
      Name      = 'AD-Domain-Services'
      Ensure    = 'Present'
      DependsOn = '[Disk]FVolume'
    }

    WindowsFeature DNS {
      Name      = 'DNS'
      Ensure    = 'Present'
      DependsOn = '[WindowsFeature]ADDS'
    }

    WindowsFeature ADDSTools {
      Name      = 'RSAT-ADDS'
      Ensure    = 'Present'
      DependsOn = '[WindowsFeature]ADDS'
    }

    WindowsFeature DNSTools {
      Name      = 'RSAT-DNS-Server'
      Ensure    = 'Present'
      DependsOn = '[WindowsFeature]DNS'
    }

    # ── Domain promotion ───────────────────────────────────────────
    ADDomain FirstDC {
      DomainName                    = $domainName
      Credential                    = $adminCreds
      SafemodeAdministratorPassword = $adminCreds
      DatabasePath                  = 'F:\NTDS'
      LogPath                       = 'F:\NTDS'
      SysvolPath                    = 'F:\SYSVOL'
      ForestMode                    = 'WinThreshold'   # Windows Server 2016 forest level
      DomainMode                    = 'WinThreshold'
      DependsOn                     = '[WindowsFeature]ADDS'
    }

    # ── Wait for AD web services before declaring done ─────────────
    ADDomainController WaitForAD {
      DomainName                    = $domainName
      Credential                    = $adminCreds
      SafemodeAdministratorPassword = $adminCreds
      DependsOn                     = '[ADDomain]FirstDC'
    }

    # ── DNS forwarder to Azure resolver ───────────────────────────
    # Forwards external queries to Azure's internal DNS (168.63.129.16)
    # so the DC can still resolve public names
    Script SetDNSForwarder {
      SetScript  = {
        $forwarder = '168.63.129.16'
        Add-DnsServerForwarder -IPAddress $forwarder -PassThru
      }
      TestScript = {
        $forwarders = Get-DnsServerForwarder
        return ($forwarders.IPAddress.IPAddressToString -contains '168.63.129.16')
      }
      GetScript  = {
        return @{ Result = (Get-DnsServerForwarder).IPAddress.IPAddressToString -join ',' }
      }
      DependsOn  = '[ADDomainController]WaitForAD'
    }

  }
}
// ============================================================================
// Key Vault Module — Secure secret storage with RBAC authorization
// Optional secret storage; the SQL connection string uses managed identity.
// ============================================================================

@description('Key Vault name (max 24 chars)')
param name string

@description('Azure region')
param location string

@description('Resource tags')
param tags object


@description('Log Analytics workspace resource ID for diagnostic settings')
param logAnalyticsWorkspaceResourceId string

// ============================================================================
// Key Vault (AVM)
// ============================================================================

module keyVault 'br/public:avm/res/key-vault/vault:0.11.0' = {
  name: '${name}-deploy'
  params: {
    name: name
    location: location
    tags: tags
    enableRbacAuthorization: true
    enablePurgeProtection: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    sku: 'standard'
    diagnosticSettings: [
      {
        workspaceResourceId: logAnalyticsWorkspaceResourceId
        logCategoriesAndGroups: [
          { categoryGroup: 'allLogs', enabled: true }
        ]
        metricCategories: [
          { category: 'AllMetrics', enabled: true }
        ]
      }
    ]
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Key Vault resource ID')
output resourceId string = keyVault.outputs.resourceId

@description('Key Vault name')
output resourceName string = keyVault.outputs.name

@description('Key Vault URI')
output vaultUri string = keyVault.outputs.uri


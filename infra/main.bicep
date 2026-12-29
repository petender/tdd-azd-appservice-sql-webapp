targetScope = 'resourceGroup'

// ============================================================================
// Parameters
// ============================================================================

@description('Azure region for all resources')
param location string = 'eastus2'

@description('Environment name used in resource naming (e.g., demo, dev)')
@minLength(1)
@maxLength(20)
param environment string

@description('Project name for tagging')
param projectName string = 'appservice-sql-webapp'

@description('Principal ID of the deploying user. Azure Developer CLI populates this automatically.')
param principalId string = ''

@description('SQL Entra ID administrator login name (display name of the deploying user)')
param sqlAdminLogin string = 'azd-admin'

// ============================================================================
// Variables
// ============================================================================

var uniqueSuffix = uniqueString(resourceGroup().id)

var tags = {
  Environment: environment
  ManagedBy: 'Bicep'
  Project: projectName
  SecurityControl: 'Ignore'
}

// Resource naming — CAF conventions
var logAnalyticsName = 'log-${projectName}-${environment}'
var appInsightsName = 'appi-${projectName}-${environment}'
var kvName = 'kv-${take('appsql', 6)}-${take(environment, 3)}-${take(uniqueSuffix, 6)}'
var sqlServerName = 'sql-${projectName}-${environment}-${take(uniqueSuffix, 4)}'
var sqlDatabaseName = 'sqldb-${projectName}-${environment}'
var appServicePlanName = 'asp-${projectName}-${environment}'
var appServiceName = 'app-${projectName}-${environment}-${take(uniqueSuffix, 4)}'

// SQL connection string using Entra ID Managed Identity auth
var sqlConnectionString = 'Server=tcp:${sqlServerName}${az.environment().suffixes.sqlServerHostname},1433;Initial Catalog=${sqlDatabaseName};Authentication=Active Directory Managed Identity;Encrypt=True;TrustServerCertificate=False;'

// ============================================================================
// Module Deployments — Phase 1: Monitoring
// ============================================================================

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring-deploy'
  params: {
    logAnalyticsName: logAnalyticsName
    appInsightsName: appInsightsName
    location: location
    tags: tags
  }
}

// ============================================================================
// Module Deployments — Phase 2: Security (Key Vault)
// ============================================================================

module keyVault 'modules/key-vault.bicep' = {
  name: 'key-vault-deploy'
  params: {
    name: kvName
    location: location
    tags: tags
    logAnalyticsWorkspaceResourceId: monitoring.outputs.logAnalyticsResourceId
  }
}

// ============================================================================
// Module Deployments — Phase 3: Data (SQL Server + Database)
// ============================================================================

module sqlServer 'modules/sql-server.bicep' = {
  name: 'sql-server-deploy'
  params: {
    serverName: sqlServerName
    databaseName: sqlDatabaseName
    location: location
    tags: tags
    sqlAdminLogin: sqlAdminLogin
    sqlAdminObjectId: principalId
  }
}

// ============================================================================
// Module Deployments — Phase 4: Compute (App Service)
// ============================================================================

module appService 'modules/app-service.bicep' = {
  name: 'app-service-deploy'
  params: {
    planName: appServicePlanName
    appName: appServiceName
    location: location
    tags: tags
    appInsightsConnectionString: monitoring.outputs.appInsightsConnectionString
    sqlConnectionString: sqlConnectionString
    logAnalyticsWorkspaceResourceId: monitoring.outputs.logAnalyticsResourceId
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('App Service default hostname')
output appServiceUrl string = 'https://${appService.outputs.defaultHostname}'

@description('App Service name')
output appServiceName string = appService.outputs.resourceName

@description('SQL Server FQDN')
output sqlServerFqdn string = sqlServer.outputs.sqlServerFqdn

@description('SQL Database name')
output sqlDatabaseName string = sqlServer.outputs.sqlDatabaseName

@description('Key Vault name')
output keyVaultName string = keyVault.outputs.resourceName

@description('Log Analytics workspace name')
output logAnalyticsName string = monitoring.outputs.logAnalyticsName

@description('Application Insights name')
output appInsightsName string = monitoring.outputs.appInsightsName

@description('Resource group name')
output resourceGroupName string = resourceGroup().name

@description('App Service principal ID (for post-deploy SQL user creation)')
output appServicePrincipalId string = appService.outputs.principalId

@description('App Service name for deployment hooks')
output AZURE_APP_SERVICE_NAME string = appService.outputs.resourceName

@description('SQL logical server name for deployment hooks')
output AZURE_SQL_SERVER_NAME string = sqlServer.outputs.resourceName

@description('Webapp endpoint for azd')
output AZURE_WEBAPP_URL string = 'https://${appService.outputs.defaultHostname}'

@description('SQL database name for deployment hooks')
output AZURE_SQL_DATABASE_NAME string = sqlServer.outputs.sqlDatabaseName

@description('SQL server FQDN for deployment hooks')
output AZURE_SQL_SERVER_FQDN string = sqlServer.outputs.sqlServerFqdn

@description('App Service identity object ID for deployment hooks')
output AZURE_APP_SERVICE_PRINCIPAL_ID string = appService.outputs.principalId

@description('SQL Entra administrator object ID for deployment hooks')
output AZURE_SQL_ADMIN_OBJECT_ID string = principalId

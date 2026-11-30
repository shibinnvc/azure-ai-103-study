// Log Analytics workspace + a workspace-based Application Insights resource.
targetScope = 'resourceGroup'

param location string
param tags object
param workspaceName string = 'log-learning'
param appInsightsName string = 'appi-learning'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: workspaceName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018' // pay per GB ingested; first 5 GB/month per billing account is free
    }
    retentionInDays: 30 // the free retention period
    workspaceCapping: {
      dailyQuotaGb: 1 // safety cap: stop ingesting after 1 GB a day
    }
  }
}

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: workspace.id // data is stored in the workspace, so one place to query
    IngestionMode: 'LogAnalytics'
  }
}

output workspaceId string = workspace.id
output workspaceName string = workspace.name
output appInsightsName string = appInsights.name
output appInsightsConnectionString string = appInsights.properties.ConnectionString

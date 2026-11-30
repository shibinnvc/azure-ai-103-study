// Lab 8 (Week 3, Day 1): Log Analytics + Application Insights + send the subscription Activity log to the workspace.
// The diagnostic setting lives at SUBSCRIPTION level, so deleting the resource group does NOT remove it:
// delete it explicitly (see the cleanup command in notes/week3.md).
targetScope = 'subscription'

param rgName string = 'rg-learning-lab8'
param location string = 'centralindia'

var tags = {
  project: 'learning'
  phase: '3'
  owner: 'shibin'
}

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgName
  location: location
  tags: tags
}

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring-${rgName}'
  scope: rg
  params: {
    location: location
    tags: tags
  }
}

// Sends the subscription's Activity log to the workspace (table: AzureActivity).
// Only events AFTER this is created are collected; past events are not back-filled.
resource activityToWorkspace 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'ds-learning-activity-to-law'
  properties: {
    workspaceId: monitoring.outputs.workspaceId
    logs: [
      { category: 'Administrative', enabled: true }
      { category: 'Policy', enabled: true }
      { category: 'Security', enabled: true }
    ]
  }
}

output workspaceName string = monitoring.outputs.workspaceName
output appInsightsName string = monitoring.outputs.appInsightsName

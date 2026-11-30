// Two VNets (prod and test) peered both ways. Address spaces MUST NOT overlap.
targetScope = 'resourceGroup'

param location string
param tags object

resource vnetProd 'Microsoft.Network/virtualNetworks@2024-01-01' = {
  name: 'vnet-prod'
  location: location
  tags: tags
  properties: {
    addressSpace: { addressPrefixes: ['10.0.0.0/16'] }
    subnets: [
      { name: 'snet-app', properties: { addressPrefix: '10.0.1.0/24' } }
    ]
  }
}

resource vnetTest 'Microsoft.Network/virtualNetworks@2024-01-01' = {
  name: 'vnet-test'
  location: location
  tags: tags
  properties: {
    addressSpace: { addressPrefixes: ['10.1.0.0/16'] } // different from prod on purpose
    subnets: [
      { name: 'snet-app', properties: { addressPrefix: '10.1.1.0/24' } }
    ]
  }
}

// Peering is one link PER direction; both are needed for state "Connected".
resource prodToTest 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-01-01' = {
  parent: vnetProd
  name: 'prod-to-test'
  properties: {
    remoteVirtualNetwork: { id: vnetTest.id }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
  }
}

resource testToProd 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-01-01' = {
  parent: vnetTest
  name: 'test-to-prod'
  properties: {
    remoteVirtualNetwork: { id: vnetProd.id }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
  }
}

output peeringAtoB string = prodToTest.name
output peeringBtoA string = testToProd.name

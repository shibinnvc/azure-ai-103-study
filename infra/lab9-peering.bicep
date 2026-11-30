// Lab 9 (Week 3, Day 3): two VNets with non-overlapping ranges, peered in BOTH directions.
// Free: VNets and peering cost nothing without traffic. Delete the group afterwards.
targetScope = 'subscription'

param rgName string = 'rg-learning-lab9'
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

module peering 'modules/peering.bicep' = {
  name: 'peering-${rgName}'
  scope: rg
  params: {
    location: location
    tags: tags
  }
}

output peeringAtoB string = peering.outputs.peeringAtoB
output peeringBtoA string = peering.outputs.peeringBtoA

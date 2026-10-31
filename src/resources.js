// Stable inventory keys are shared by saves, recipes, visuals, and pickup labels.
// Adding a resource here gives older inventories a zero balance on load.
export const MINERALS = Object.freeze({
  ferrite: Object.freeze({ name: 'Ferrit', symbol: 'FE', color: '#edc382', shape: 'cluster', uses: ['repair', 'armor', 'pulse', 'missile-hull'] }),
  crystal: Object.freeze({ name: 'Kristal', symbol: 'KR', color: '#80f1d2', shape: 'shards', uses: ['shield', 'laser', 'reactor'] }),
  iridium: Object.freeze({ name: 'İridyum', symbol: 'IR', color: '#bba5ff', shape: 'hexagon', uses: ['laser', 'microwave', 'missile-guidance'] }),
});
export const RESOURCE_KEYS = Object.freeze(Object.keys(MINERALS));
export const emptyInventory = () => Object.fromEntries(RESOURCE_KEYS.map(key => [key, 0]));

// Design backlog, deliberately excluded from loot and inventory until their systems exist.
export const PLANNED_MINERALS = Object.freeze({
  ember: Object.freeze({ name: 'Kor taşı', uses: ['magma', 'plasma'] }),
  novaCore: Object.freeze({ name: 'Nova çekirdeği parçası', uses: ['nova-crafting'] }),
});

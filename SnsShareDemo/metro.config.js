const path = require('path');
const {getDefaultConfig, mergeConfig} = require('@react-native/metro-config');

/** @type {import('@react-native/metro-config').MetroConfig} */
const config = {
  watchFolders: [path.resolve(__dirname, '../SnsShare')],
};

module.exports = mergeConfig(getDefaultConfig(__dirname), config);

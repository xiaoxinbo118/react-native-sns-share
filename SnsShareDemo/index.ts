import {AppRegistry} from 'react-native';
import Sns from 'react-native-sns-share';
import App from './App';
import {name as appName} from './app.json';

Sns.snsSocial.registerApp(
  {
    wechart: 'wx111111',
    weibo: null,
    qq: '3333333',
  },
  {weibo: null},
  'testing',
);

AppRegistry.registerComponent(appName, () => App);

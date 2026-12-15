export default defineAppConfig({
  pages: [
    'pages/select-role/index',
    'pages/index/index',
    'pages/pilot/index',
    'pages/pilot/hall',
    'pages/pilot/work',
    'pages/pilot/profile',
    'pages/pilot/task-detail',
    'pages/pilot/prepare',
    'pages/pilot/report',
    'pages/order-detail/index',
    'pages/quotes/index',
    'pages/survey/index',
    'pages/monitor/index',
    'pages/acceptance/index',
    'pages/orders/index',
    'pages/profile/index'
  ],
  entryPagePath: 'pages/select-role/index',
  window: {
    backgroundTextStyle: 'light',
    navigationBarBackgroundColor: '#F7F8FA',
    navigationBarTitleText: '叫个飞手',
    navigationBarTextStyle: 'black',
    backgroundColor: '#F7F8FA'
  },
  permission: {
    'scope.userLocation': {
      desc: '用于展示当前位置和周边飞手分布'
    }
  },
  requiredPrivateInfos: [
    'getLocation',
    'chooseLocation',
  ],
  tabBar: {
    color: '#9CA3AF',
    selectedColor: '#19B56B',
    backgroundColor: '#FFFFFF',
    borderStyle: 'black',
    list: [
      {
        pagePath: 'pages/index/index',
        text: '首页',
        iconPath: 'assets/tabbar/home.png',
        selectedIconPath: 'assets/tabbar/home-selected.png'
      },
      {
        pagePath: 'pages/orders/index',
        text: '任务',
        iconPath: 'assets/tabbar/orders.png',
        selectedIconPath: 'assets/tabbar/orders-selected.png'
      },
      {
        pagePath: 'pages/profile/index',
        text: '我的',
        iconPath: 'assets/tabbar/profile.png',
        selectedIconPath: 'assets/tabbar/profile-selected.png'
      }
    ]
  }
})

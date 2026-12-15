export default defineAppConfig({
  pages: [
    'pages/index/index',
    'pages/hall/index',
    'pages/survey/index',
    'pages/prepare/index',
    'pages/work/index',
    'pages/profile/index'
  ],
  window: {
    backgroundTextStyle: 'light',
    navigationBarBackgroundColor: '#F7F8FA',
    navigationBarTitleText: '农飞侠飞手端',
    navigationBarTextStyle: 'black',
    backgroundColor: '#F7F8FA'
  },
  tabBar: {
    color: '#9CA3AF',
    selectedColor: '#19B56B',
    backgroundColor: '#FFFFFF',
    borderStyle: 'black',
    list: [
      {
        pagePath: 'pages/index/index',
        text: '任务',
        iconPath: 'assets/tabbar/tasks.png',
        selectedIconPath: 'assets/tabbar/tasks-selected.png'
      },
      {
        pagePath: 'pages/hall/index',
        text: '接单',
        iconPath: 'assets/tabbar/hall.png',
        selectedIconPath: 'assets/tabbar/hall-selected.png'
      },
      {
        pagePath: 'pages/work/index',
        text: '作业',
        iconPath: 'assets/tabbar/work.png',
        selectedIconPath: 'assets/tabbar/work-selected.png'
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

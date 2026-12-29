import router from '@ohos.router';
import { Video } from '../viewmodel/video';

interface WaterFlowConst {
  WATER_FLOW_LAYOUT_WEIGHT: number;
  WATER_FLOW_COLUMNS_TEMPLATE: string;
}

const Const: WaterFlowConst = {
  WATER_FLOW_LAYOUT_WEIGHT: 1,
  WATER_FLOW_COLUMNS_TEMPLATE: "1fr 1fr"
};

class VideoDataSource implements IDataSource {
  private listeners: DataChangeListener[] = []
  private page: Video[]
  private count: number

  constructor(page: Video[]) {
    this.page = page
    this.count = page.length
  }

  totalCount(): number {
    return this.count
  }

  // 每页展示同一组本地视频，只需记录已加载的条数。
  getData(index: number): Video {
    return this.page[index % this.page.length]
  }

  loadMoreVideos(): void {
    for (let i = 0; i < this.page.length; i++) {
      const index: number = this.count++
      this.listeners.forEach((listener: DataChangeListener) => listener.onDataAdd(index))
    }
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index: number = this.listeners.indexOf(listener)
    if (index >= 0) {
      this.listeners.splice(index, 1)
    }
  }
}

@Entry
@Component
struct VideoList {
  @StorageLink('favoriteVideos') favoriteList: string[] = []
  private videos: VideoDataSource = new VideoDataSource([
    new Video($r('app.media.forest'), $rawfile('forest.mp4'), "哈尔滨森林博物馆"),
    new Video($r('app.media.snow'), $rawfile('snow.mp4'), "雪雕艺术"),
    new Video($r('app.media.paper'), $rawfile('paper.mp4'), "剪纸东林"),
    new Video($r('app.media.Delta'), $rawfile('Delta.mp4'), "三角洲"),
    new Video($r('app.media.Assault'), $rawfile('Assault.mp4'), "猛攻节"),
    new Video($r('app.media.stm32'), $rawfile('stm32.mp4'), "stm32NFC宣传"),
    new Video($r('app.media.key'), $rawfile('key.mp4'), "按键控制教程"),
    new Video($r('app.media.uart'), $rawfile('uart.mp4'), "串口解析")
  ])

  build() {
    Column() {
      Row() {
        Button("返回登录")
          .onClick(() => {
            router.replaceUrl({ url: "pages/Index" })  // 替换路由防止返回
          })
          .margin({ right: 16 })

        Text("视频列表")
          .fontSize(24)
          .fontWeight(FontWeight.Bolder)

        Button("我的收藏")
          .margin({ left: 16 })
          .onClick(() => {
            router.pushUrl({ url: "pages/Favorite" })
          })
      }
      .margin({ left: 10, bottom: 12, top: 12 })

      WaterFlow() {
        LazyForEach(this.videos, (item: Video, index: number) => {
          FlowItem() {
            Column() {
              Image(item.video_image)
                .width('100%')
                .height(index % 3 === 0 ? 180 : index % 3 === 1 ? 140 : 160)  // 三种不同的高度
                .borderRadius(8)
                .onClick(() => {
                  router.pushUrl({
                    url: "pages/VideoPlayer",
                    params: {
                      video_src: item.video_src,
                      video_image: item.video_image,
                      video_name: item.video_name
                    }
                  });
                });

              Text(item.video_name)
                .margin({ top: 8 })
                .textAlign(TextAlign.Center)
                .fontSize(16);

              Button(this.favoriteList.includes(item.video_name) ? "取消收藏" : "收藏")
                .margin({ top: 5 })
                .onClick(() => {
                  const idx = this.favoriteList.indexOf(item.video_name);
                  if (idx >= 0) {
                    this.favoriteList.splice(idx, 1);
                  } else {
                    this.favoriteList.push(item.video_name);
                  }
                });
            }
            .padding(8)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .shadow({ radius: 4, color: '#888888', offsetX: 2, offsetY: 2 })
          }
        }, (_item: Video, index: number): string => index.toString())
      }
      .layoutWeight(Const.WATER_FLOW_LAYOUT_WEIGHT)
      .layoutDirection(FlexDirection.Column)
      .columnsTemplate(Const.WATER_FLOW_COLUMNS_TEMPLATE)
      .columnsGap(12)
      .rowsGap(12)
      .margin({ left: 12, right: 12 })
      .onReachEnd(() => {
        // 触底加载更多
        this.videos.loadMoreVideos()
      })
    }
    .width('100%')
  }
}

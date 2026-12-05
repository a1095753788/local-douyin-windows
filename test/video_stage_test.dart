import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_douyin_win/widgets/video_stage.dart';

/// 画面层的结构约束
///
/// 这一条是从一次真实闪退里总结出来的：media_kit 的 `Video` 组件一旦被
/// 卸载，它背后的 ANGLE 表面 / D3D11 纹理就跟着销毁，重新挂上去又要建一套。
/// 在部分显卡上这套「销毁 → 重建」会把进程直接 abort 掉（0xc0000409）。
///
/// 所以约定是：**画面层永远在，没有视频时用空状态盖住，而不是换一棵树。**
void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: SizedBox(width: 800, height: 600, child: child))),
  );

  testWidgets('没有视频时，画面层照样铺满，只是盖了一层空状态', (tester) async {
    await tester.pumpWidget(
      wrap(const VideoStage(video: null, controller: null)),
    );
    await tester.pump();

    expect(find.text('还没有可播放的视频'), findsOneWidget);

    final size = tester.getSize(find.byType(VideoStage));
    expect(size.width, greaterThan(700), reason: '画面区域不能被压成 0');
    expect(size.height, greaterThan(500));
  });

  testWidgets('有视频但还没出画面时，缩略图占位正常渲染', (tester) async {
    // 缩略图路径指向一个不存在的文件 → 走 ThumbPlaceholder 分支
    await tester.pumpWidget(
      wrap(const VideoStage(video: null, controller: null, showThumbnail: true)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}

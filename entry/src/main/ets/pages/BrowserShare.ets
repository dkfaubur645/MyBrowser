// =====================================================
// BrowserShare.ets
// 网页分享工具
//
// 使用方式：
//   import { shareWebPage } from './BrowserShare';
//   shareWebPage(context, url, title);
// =====================================================

import { common } from '@kit.AbilityKit';
import { systemShare } from '@kit.ShareKit';
import { uniformTypeDescriptor as utd  } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 调用系统分享面板分享当前网页
 * @param context  UIAbilityContext，传 getContext(this) 即可
 * @param url      要分享的网页 URL
 * @param title    网页标题，可选
 */
export function shareWebPage(context: common.UIAbilityContext, pageUrl: string, title: string = ''): void {
  if (!pageUrl || pageUrl === 'about:blank') return;

  try {
    // 构造分享数据
    const shareData = new systemShare.SharedData({
      utd: utd.UniformDataType.HYPERLINK,
      content: pageUrl,
      title: title || pageUrl,
    });

    // 构造分享控制器
    const controller = new systemShare.ShareController(shareData);

    // 启动系统分享面板
    controller.show(context, {
      selectionMode: systemShare.SelectionMode.SINGLE,
      previewMode: systemShare.SharePreviewMode.DETAIL,
    });
  } catch (e) {
    const err = e as BusinessError;
    console.error('[BrowserShare] shareWebPage failed:', err.message);
  }
}

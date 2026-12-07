import { NextResponse } from 'next/server';

import { getCacheTime } from '@/lib/config';

export const runtime = 'nodejs';

const BANGUMI_IMAGE_HOSTS = new Set(['lain.bgm.tv', 'bgm.tv']);

// lain.bgm.tv 在国内不可达，浏览器直连封面会全部空白。
// 只改写 Bangumi 图床地址，其它地址原样返回。
function proxyBangumiImage(url?: string) {
  if (!url) return '';
  const httpsUrl = url.replace(/^http:\/\//i, 'https://');
  try {
    const parsed = new URL(httpsUrl);
    if (
      (parsed.protocol !== 'https:' && parsed.protocol !== 'http:') ||
      !BANGUMI_IMAGE_HOSTS.has(parsed.hostname)
    ) {
      return httpsUrl;
    }
  } catch {
    return httpsUrl;
  }
  return `https://images.weserv.nl/?url=${encodeURIComponent(
    httpsUrl.replace(/^https?:\/\//, '')
  )}&w=400&we&output=jpg`;
}

export async function GET() {
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), 10000);

  try {
    const response = await fetch('https://api.bgm.tv/calendar', {
      signal: controller.signal,
      headers: {
        'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36',
        Accept: 'application/json',
      },
    });
    clearTimeout(timeoutId);

    if (!response.ok) {
      throw new Error(`HTTP error! Status: ${response.status}`);
    }

    const data = await response.json();
    if (Array.isArray(data)) {
      for (const day of data) {
        for (const item of day?.items || []) {
          if (!item?.images) continue;
          for (const key of Object.keys(item.images)) {
            item.images[key] = proxyBangumiImage(item.images[key]);
          }
        }
      }
    }
    const cacheTime = await getCacheTime();

    return NextResponse.json(data, {
      headers: {
        'Cache-Control': `public, max-age=${cacheTime}, s-maxage=${cacheTime}`,
        'CDN-Cache-Control': `public, s-maxage=${cacheTime}`,
        'Vercel-CDN-Cache-Control': `public, s-maxage=${cacheTime}`,
      },
    });
  } catch (error) {
    clearTimeout(timeoutId);
    return NextResponse.json(
      { error: '获取番剧日历失败', details: (error as Error).message },
      { status: 500 }
    );
  }
}

#!/usr/bin/env python3
"""
B站视频字幕提取工具
用法: python extract_bilibili_subtitles.py [BV号或完整URL]

示例:
  python extract_bilibili_subtitles.py BV1tew5zVEDf
  python extract_bilibili_subtitles.py https://www.bilibili.com/video/BV1tew5zVEDf/
"""

import json
import re
import sys
import urllib.request
import urllib.error


HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Referer": "https://www.bilibili.com",
}

# 如果设置了SESSDATA环境变量或在此处填入，可以获取AI自动生成的字幕
import os
SESSDATA = os.environ.get("BILI_SESSDATA", "")


def get_cookie_header() -> str:
    if SESSDATA:
        return f"SESSDATA={SESSDATA}"
    return ""


def extract_bvid(url_or_bvid: str) -> str:
    """从URL或直接输入中提取BV号"""
    match = re.search(r"(BV[a-zA-Z0-9]+)", url_or_bvid)
    if match:
        return match.group(1)
    raise ValueError(f"无法从 '{url_or_bvid}' 中提取BV号")


def api_get(url: str) -> dict:
    """发起GET请求并返回JSON"""
    headers = dict(HEADERS)
    cookie = get_cookie_header()
    if cookie:
        headers["Cookie"] = cookie
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))


def get_video_info(bvid: str) -> dict:
    """获取视频基本信息(aid, cid, 分P列表等)"""
    url = f"https://api.bilibili.com/x/web-interface/view?bvid={bvid}"
    data = api_get(url)
    if data["code"] != 0:
        raise RuntimeError(f"获取视频信息失败: {data.get('message', data['code'])}")
    return data["data"]


def get_player_info(bvid: str, cid: int) -> dict:
    """获取播放器信息(含字幕列表)"""
    url = f"https://api.bilibili.com/x/player/v2?bvid={bvid}&cid={cid}"
    data = api_get(url)
    if data["code"] != 0:
        raise RuntimeError(f"获取播放器信息失败: {data.get('message', data['code'])}")
    return data["data"]


def download_subtitle(subtitle_url: str) -> list:
    """下载字幕JSON内容"""
    if subtitle_url.startswith("//"):
        subtitle_url = "https:" + subtitle_url
    data = api_get(subtitle_url)
    return data.get("body", data) if isinstance(data, dict) else data


def format_srt_time(seconds: float) -> str:
    """将秒数转换为SRT时间格式 HH:MM:SS,mmm"""
    h = int(seconds // 3600)
    m = int((seconds % 3600) // 60)
    s = int(seconds % 60)
    ms = int((seconds - int(seconds)) * 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"


def save_srt(subtitles: list, filename: str):
    """保存为SRT格式"""
    with open(filename, "w", encoding="utf-8") as f:
        for i, item in enumerate(subtitles, 1):
            start = format_srt_time(item["from"])
            end = format_srt_time(item["to"])
            content = item["content"]
            f.write(f"{i}\n{start} --> {end}\n{content}\n\n")
    print(f"[SRT] 已保存: {filename} ({len(subtitles)} 条字幕)")


def save_txt(subtitles: list, filename: str):
    """保存为纯文本格式"""
    with open(filename, "w", encoding="utf-8") as f:
        for item in subtitles:
            f.write(item["content"] + "\n")
    print(f"[TXT] 已保存: {filename} ({len(subtitles)} 条字幕)")


def main():
    if len(sys.argv) < 2:
        input_str = "BV1tew5zVEDf"  # 默认: 谢赛宁7小时访谈
        print(f"未指定视频，使用默认: {input_str}")
    else:
        input_str = sys.argv[1]

    bvid = extract_bvid(input_str)
    print(f"BV号: {bvid}")

    # 1. 获取视频信息
    print("正在获取视频信息...")
    video_info = get_video_info(bvid)
    title = video_info["title"]
    pages = video_info["pages"]
    print(f"标题: {title}")
    print(f"分P数: {len(pages)}")

    # 安全化文件名
    safe_title = re.sub(r'[\\/:*?"<>|]', '_', title)[:80]

    total_subtitles_found = 0

    for page in pages:
        cid = page["cid"]
        part_name = page["part"]
        page_num = page["page"]
        print(f"\n--- 第{page_num}P: {part_name} (cid={cid}) ---")

        # 2. 获取播放器信息
        try:
            player_info = get_player_info(bvid, cid)
        except Exception as e:
            print(f"  获取播放器信息失败: {e}")
            continue

        subtitle_info = player_info.get("subtitle", {})
        subtitle_list = subtitle_info.get("subtitles", [])

        if not subtitle_list:
            print("  未找到字幕（该视频可能没有CC字幕）")
            continue

        print(f"  找到 {len(subtitle_list)} 个字幕轨道:")
        for sub in subtitle_list:
            lang = sub.get("lan_doc", sub.get("lan", "unknown"))
            sub_url = sub.get("subtitle_url", "")
            print(f"    - {lang}: {sub_url[:80]}...")

            # 3. 下载字幕
            try:
                subtitles = download_subtitle(sub_url)
            except Exception as e:
                print(f"    下载失败: {e}")
                continue

            if not subtitles:
                print("    字幕内容为空")
                continue

            total_subtitles_found += len(subtitles)

            # 4. 保存
            lang_code = sub.get("lan", "unknown")
            if len(pages) > 1:
                base = f"{safe_title}_P{page_num}_{lang_code}"
            else:
                base = f"{safe_title}_{lang_code}"

            save_srt(subtitles, f"{base}.srt")
            save_txt(subtitles, f"{base}.txt")

    print(f"\n========================================")
    if total_subtitles_found > 0:
        print(f"完成! 共提取 {total_subtitles_found} 条字幕")
    else:
        print("未找到任何字幕。")
        print("可能的原因:")
        print("  1. 该视频没有上传CC字幕")
        print("  2. 字幕是硬编码在视频画面中的（无法通过API提取）")
        print("  3. 需要登录才能获取字幕（可设置Cookie）")
        print()
        print("如果视频有AI自动生成字幕，可以尝试添加Cookie:")
        print("  在浏览器中登录B站，获取Cookie中的SESSDATA值，")
        print("  然后设置环境变量: export BILI_SESSDATA=你的SESSDATA")
        print("  或者使用 yt-dlp --cookies-from-browser chrome 来提取")


if __name__ == "__main__":
    main()

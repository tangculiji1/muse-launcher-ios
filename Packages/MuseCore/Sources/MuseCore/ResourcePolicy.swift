import Foundation

/// Memory & lifecycle policy for iOS `WKWebView` pool (Jetsam-aware).
public enum ResourcePolicy {

    private static let gb: UInt64 = 1024 * 1024 * 1024

    /// Throttle interval for cookie-based login detection (seconds).
    public static let loggedProbeThrottleSeconds: TimeInterval = 2.0

    /// Background delayed eviction wait before releasing inactive WebViews (30 minutes).
    /// 栗子屋常驻：切后台短时间回来不销毁妹妹们的 WebView，免得每次打开都要重新连接；
    /// 真正的内存压力走 handleMemoryWarning 立即回收，不靠这个计时器。
    public static let backgroundEvictDelaySeconds: TimeInterval = 1800.0

    /// Max retention age for temporary upload/download cache files (1 hour).
    public static let tempCacheMaxAgeSeconds: TimeInterval = 3600.0

    /// Recommended concurrent alive `WKWebView` count based on physical RAM.
    /// 五朵金花常驻需要四个妹妹账号同时活着，旧的 3 上限会让她们轮流被 LRU 销毁重连：
    /// - `< 5 GB`: 2 WebViews (active + 1 warm)
    /// - `5–7 GB` (6 GB 机型，physicalMemory 约 5.x GB): 4 WebViews
    /// - `>= 7 GB` (iPhone 16 Pro Max 8 GB，physicalMemory 约 7.x GB): 6 WebViews，四个妹妹全常驻还有余量
    public static func recommendedWebViewCapacity(totalMemBytes: UInt64) -> Int {
        if totalMemBytes < 5 * gb {
            return 2
        }
        if totalMemBytes < 7 * gb {
            return 4
        }
        return 6
    }

    /// Deletes stale regular files older than `maxAgeSeconds` inside `directory`.
    @discardableResult
    public static func cleanupStaleFiles(
        in directory: URL,
        now: Date = Date(),
        maxAgeSeconds: TimeInterval = tempCacheMaxAgeSeconds
    ) -> Int {
        guard maxAgeSeconds >= 0 else { return 0 }
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }

        var deleted = 0
        for fileURL in items {
            guard let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .contentModificationDateKey]),
                  values.isRegularFile == true,
                  let modDate = values.contentModificationDate else {
                continue
            }
            if now.timeIntervalSince(modDate) >= maxAgeSeconds {
                if (try? fm.removeItem(at: fileURL)) != nil {
                    deleted += 1
                }
            }
        }
        return deleted
    }
}

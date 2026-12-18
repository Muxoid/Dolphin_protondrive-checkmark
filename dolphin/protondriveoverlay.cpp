// Dolphin badge: a green check on files in ~/protondrive that are on this computer and synced.
// protondrive-sync marks a synced file with the attribute user.protondrive.synced = "inode:size:mtime_ns",
// and touches ~/.local/state/protondrive-sync/stamp after each pass. See build.sh.
#include <KOverlayIconPlugin>
#include <QDir>
#include <QFile>
#include <QFileSystemWatcher>
#include <QHash>
#include <QUrl>
#include <sys/stat.h>
#include <sys/xattr.h>

class ProtonDriveOverlay : public KOverlayIconPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID "org.kde.overlayicon.protondrive")
public:
    explicit ProtonDriveOverlay(QObject *parent = nullptr)
        : KOverlayIconPlugin(parent)
        , m_root(QDir::homePath() + QStringLiteral("/protondrive/"))
        , m_stamp(QDir::homePath() + QStringLiteral("/.local/state/protondrive-sync/stamp"))
    {
        m_watch.addPath(m_stamp);
        connect(&m_watch, &QFileSystemWatcher::fileChanged, this, &ProtonDriveOverlay::refresh);
    }

    QStringList getOverlays(const QUrl &url) override
    {
        if (!url.isLocalFile())
            return {};
        const QString path = url.toLocalFile();
        if (!path.startsWith(m_root))
            return {};
        if (m_seen.size() > 20000)
            m_seen.clear();
        const bool ok = synced(path);
        m_seen.insert(url, ok);
        return icons(ok);
    }

private:
    static QStringList icons(bool ok)
    {
        return ok ? QStringList{QStringLiteral("vcs-normal")} : QStringList{};
    }
    static bool synced(const QString &path)
    {
        const QByteArray p = QFile::encodeName(path);
        struct stat st;
        char buf[128];
        if (lstat(p.constData(), &st) != 0 || !S_ISREG(st.st_mode))
            return false;
        const ssize_t n = lgetxattr(p.constData(), "user.protondrive.synced", buf, sizeof buf);
        if (n <= 0)
            return false;
        const qlonglong ns = qlonglong(st.st_mtim.tv_sec) * 1000000000LL + st.st_mtim.tv_nsec;
        return QByteArray(buf, n) == QByteArray::number(qulonglong(st.st_ino)) + ':' + QByteArray::number(qlonglong(st.st_size)) + ':' + QByteArray::number(ns);
    }
    void refresh()
    {
        if (!m_watch.files().contains(m_stamp))
            m_watch.addPath(m_stamp);
        const auto seen = m_seen;
        for (auto it = seen.cbegin(); it != seen.cend(); ++it) {
            const bool ok = synced(it.key().toLocalFile());
            if (ok != it.value()) {
                m_seen.insert(it.key(), ok);
                Q_EMIT overlaysChanged(it.key(), icons(ok));
            }
        }
    }
    const QString m_root, m_stamp;
    QFileSystemWatcher m_watch;
    QHash<QUrl, bool> m_seen;
};

#include "protondriveoverlay.moc"

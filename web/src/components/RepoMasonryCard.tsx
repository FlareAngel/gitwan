import { useState } from 'react';
import { Star } from 'lucide-react';
import type { RepoItem } from '../types/gitwan';
import { formatCompactNumber, languageColor, rewriteImageUrl } from '../lib/constants';
import { useApp } from '../context/AppContext';
import { GeekPoster } from './GeekPoster';

export function RepoMasonryCard({
  repo,
  onOpen,
  onTopicClick,
}: {
  repo: RepoItem;
  onOpen: (repo: RepoItem) => void;
  onTopicClick?: (topic: string) => void;
}) {
  const { starredIds, toggleStar, settings } = useApp();
  const [imgFailed, setImgFailed] = useState(false);

  const isStarred = starredIds.has(repo.id);
  const isRealtimeRaw = Boolean(repo.isRealtimeSearch && !repo.aiEnriched);
  const hasImage = !imgFailed && repo.coverType !== 'poster' && repo.images && repo.images.length > 0;
  const coverUrl = hasImage ? rewriteImageUrl(repo.images[0], settings.imageProxyTemplate) : null;
  const avatarUrl = repo.avatarUrl ? rewriteImageUrl(repo.avatarUrl, settings.imageProxyTemplate) : '';

  const clampedAspect = isRealtimeRaw
    ? 1.18
    : Math.min(1.28, Math.max(0.78, repo.aspectHint || 1.05));

  const visibleTags: string[] = [
    ...(repo.reFeatured ? ['热度再起'] : []),
    ...(repo.topics ?? []).slice(0, 2),
  ].slice(0, 2);

  const displayTitle = isRealtimeRaw
    ? repo.desc || repo.id
    : repo.zhTitle || repo.desc || repo.id;

  return (
    <article
      onClick={() => onOpen(repo)}
      className="group cursor-pointer overflow-hidden rounded-[14px] border transition-all duration-200 hover:-translate-y-0.5"
      style={{
        backgroundColor: 'var(--gw-card)',
        borderColor: 'var(--gw-border)',
        boxShadow: 'var(--gw-shadow)',
      }}
    >
      {/* Cover image or dynamic geek poster */}
      <div
        className="relative w-full overflow-hidden"
        style={{ aspectRatio: String(clampedAspect), backgroundColor: 'var(--gw-chip-bg)' }}
      >
        {coverUrl ? (
          <img
            src={coverUrl}
            alt={repo.name}
            loading="lazy"
            onError={() => setImgFailed(true)}
            className="h-full w-full object-cover transition-transform duration-300 group-hover:scale-[1.03]"
          />
        ) : (
          <GeekPoster repo={repo} compact />
        )}

        {/* Top-left realtime or hot delta badge */}
        {(isRealtimeRaw || repo.starsDelta24h >= 50) && (
          <div className="absolute top-2 left-2 rounded-lg bg-black/58 px-1.5 py-0.5 text-[10px] font-bold text-white backdrop-blur-md">
            {isRealtimeRaw ? '原仓' : `+${formatCompactNumber(repo.starsDelta24h)}/日`}
          </div>
        )}

        {/* Top-right frosted glass pill: stars + language dot */}
        <div className="absolute top-2 right-2 flex items-center gap-1 rounded-full border border-white/15 bg-black/60 px-2 py-0.5 text-[10.5px] font-bold text-white backdrop-blur-md">
          <Star className="h-3 w-3 fill-amber-400 text-amber-400" />
          <span>{formatCompactNumber(repo.stars)}</span>
          {repo.language && (
            <span
              className="ml-0.5 inline-block h-1.5 w-1.5 rounded-full"
              style={{ backgroundColor: languageColor(repo.language) }}
              title={repo.language}
            />
          )}
        </div>
      </div>

      {/* Bottom restrained geek typography */}
      <div className="p-2.5 sm:p-3">
        <h3
          className="line-clamp-2 text-[13.5px] font-bold leading-snug"
          style={{ color: 'var(--gw-ink-primary)' }}
        >
          {displayTitle}
        </h3>

        {repo.aiRecommendReason && (
          <p
            className="mt-1 line-clamp-2 text-[11.5px] leading-snug"
            style={{ color: 'var(--gw-accent)' }}
          >
            AI: {repo.aiRecommendReason}
          </p>
        )}

        {visibleTags.length > 0 && (
          <div className="mt-1.5 flex flex-wrap gap-1">
            {visibleTags.map((tag) => {
              const hot = tag === '热度再起';
              return (
                <button
                  key={tag}
                  type="button"
                  onClick={(e) => {
                    e.stopPropagation();
                    if (!hot) onTopicClick?.(tag);
                  }}
                  className="max-w-full truncate rounded-md px-1.5 py-0.5 text-[10.5px] font-semibold transition-opacity hover:opacity-80"
                  style={{
                    backgroundColor: hot ? 'var(--gw-accent-soft)' : 'var(--gw-chip-bg)',
                    color: hot ? 'var(--gw-accent)' : 'var(--gw-ink-muted)',
                  }}
                >
                  {hot ? '🔥 热度再起' : `#${tag}`}
                </button>
              );
            })}
          </div>
        )}

        <div className="mt-2.5 flex items-center gap-1.5">
          {avatarUrl ? (
            <img
              src={avatarUrl}
              alt={repo.owner}
              loading="lazy"
              className="h-[18px] w-[18px] shrink-0 rounded-full object-cover"
            />
          ) : (
            <div
              className="flex h-[18px] w-[18px] shrink-0 items-center justify-center rounded-full text-[9px] font-bold"
              style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-muted)' }}
            >
              {repo.owner.slice(0, 1).toUpperCase()}
            </div>
          )}
          <span
            className="min-w-0 flex-1 truncate text-[11.5px] font-medium"
            style={{ color: 'var(--gw-ink-muted)' }}
          >
            {repo.owner}
          </span>
          <button
            type="button"
            aria-label={isStarred ? '取消标星' : '标星'}
            onClick={(e) => {
              e.stopPropagation();
              void toggleStar(repo);
            }}
            className="rounded-full p-1 transition-transform active:scale-90"
            style={{ color: isStarred ? '#F59E0B' : 'var(--gw-ink-muted)' }}
          >
            <Star className={`h-4 w-4 ${isStarred ? 'fill-amber-500 text-amber-500' : ''}`} />
          </button>
        </div>
      </div>
    </article>
  );
}

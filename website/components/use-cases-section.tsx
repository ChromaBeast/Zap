export function UseCasesSection() {
  const stories = [
    {
      avatar: "🎬",
      persona: "Video Editors & Content Creators",
      quote:
        "“I shoot 4K ProRes on my phone and edit on my Windows workstation. Before Zap, I spent half my day uploading to Drive. Now I just open Zap on both screens and beam 20 GB of raw takes across our local Wi-Fi in under 3 minutes.”",
      stat: "100+ MB/s",
      statLabel: "Local transfer rate",
    },
    {
      avatar: "✈️",
      persona: "Remote Workers & Travelers",
      quote:
        "“On long flights or trains with zero internet access, sending a photo archive or deck to a colleague used to be impossible without hunting for a USB flash drive. With Zap’s Offline Hotspot mode, we connect directly phone-to-laptop without a cell signal.”",
      stat: "Zero Internet",
      statLabel: "Required in offline mode",
    },
    {
      avatar: "💻",
      persona: "Developers & Sysadmins",
      quote:
        "“Moving multi-gigabyte build artifacts, Docker image tarballs, and test datasets between Linux/Windows and mobile devices is seamless. Folder trees are preserved, and SHA-256 checksums give me mathematical proof nothing was corrupted.”",
      stat: "100% Bit-Perfect",
      statLabel: "SHA-256 integrity validation",
    },
  ];

  return (
    <div className="use-cases-grid">
      {stories.map((story) => (
        <article key={story.persona} className="story-card">
          <div className="story-card__top">
            <span className="story-card__avatar">{story.avatar}</span>
            <div className="story-card__meta">
              <strong>{story.persona}</strong>
              <div className="story-card__stat-badge">
                <span>{story.stat}</span> · <small>{story.statLabel}</small>
              </div>
            </div>
          </div>
          <p className="story-card__quote">{story.quote}</p>
        </article>
      ))}
    </div>
  );
}

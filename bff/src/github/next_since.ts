const sincePattern = /^(0|[1-9][0-9]*)$/;

export function nextSinceFromLink(link: string | null): number | null {
  if (link === null || link.length === 0) {
    return null;
  }

  const href = /<([^>]+)>;\s*rel="next"/.exec(link)?.[1];
  if (href === undefined) {
    return null;
  }

  let url: URL;
  try {
    url = new URL(href);
  } catch {
    return null;
  }

  const since = url.searchParams.get('since');
  if (since === null || !sincePattern.test(since)) {
    return null;
  }

  const value = Number(since);
  if (!Number.isSafeInteger(value)) {
    return null;
  }
  return value;
}

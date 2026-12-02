#!/usr/bin/env python3
"""Post a Ronin release to Discord (webhook in the DISCORD_WEBHOOK secret). Usage: discord_post.py <tag> | test"""
import json, os, re, sys, urllib.request

hook = os.environ.get('DISCORD_WEBHOOK', '').strip()
if not hook:
    print('DISCORD_WEBHOOK is not set: nothing posted'); sys.exit(0)
arg = sys.argv[1] if len(sys.argv) > 1 else 'test'
CF = 'https://www.curseforge.com/wow/addons/ronin'
SITE = 'https://ron1n.cc'
GOLD = 0xF0BB5C

if arg == 'test':
    title, url = 'Ronin - test post', SITE
    desc = 'If you can read this, Ronin release announcements will appear here automatically.'
else:
    ver = arg.lstrip('v')
    text = open('CHANGELOG.txt', encoding='utf-8').read()
    first = re.split(r'\n(?=RONIN - GSE SUITE \d)', text.strip())[0]
    lines = first.split('\n')
    head, body = lines[0], '\n'.join(lines[1:]).strip()
    if len(body) > 1500:
        body = body[:1500].rsplit('\n', 1)[0] + '\n...'
    m = re.search(r'\((Retail pack [^)]*)\)', head)
    title, url = 'Ronin %s is out' % ver, CF
    desc = (('*' + m.group(1) + '*\n\n') if m else '') + body
desc += '\n\n**Download:** [CurseForge](%s) · [ron1n.cc](%s)\nOpen /ronin and press Update.' % (CF, SITE)
payload = {
    'username': 'Ronin',
    'avatar_url': SITE + '/assets/logo-256.png',
    'embeds': [{
        'title': title, 'url': url, 'description': desc[:4000], 'color': GOLD,
        'thumbnail': {'url': SITE + '/assets/logo-256.png'},
        'footer': {'text': 'Ronin - GSE SUITE · free GSE macros for Retail and WoW: Forever'},
    }],
    'allowed_mentions': {'parse': []},
}
import urllib.error

def send(p):
    req = urllib.request.Request(hook, data=json.dumps(p).encode(), headers={'Content-Type': 'application/json', 'User-Agent': 'Ronin-release'})
    with urllib.request.urlopen(req) as r:
        print('Discord:', r.status)

try:
    send(payload)
except urllib.error.HTTPError as e:
    body = e.read().decode('utf-8', 'replace')
    print('Discord said:', e.code, body[:500])
    # a webhook of a FORUM channel needs a thread: every release becomes its own forum post
    if e.code == 400 and ('thread_name' in body or 'thread_id' in body or '220001' in body):
        payload['thread_name'] = title[:100]
        send(payload)
    else:
        raise

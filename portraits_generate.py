from pathlib import Path
p=Path(__file__).parent/'assets'/'portraits'
p.mkdir(exist_ok=True)
# Original hand-authored cartoon vector portraits, six coordinated character palettes.
palettes=[('#9d69bd','#c9a0e9','#a4c5e9','#70468f'),('#333e5b','#657eac','#7fd3d4','#325370'),('#8b5939','#c58b5d','#9bd5a0','#3a7654'),('#536b81','#94adc1','#b3e8ab','#405c48'),('#7c3f60','#be79a4','#f5c4a7','#8b4773'),('#805642','#c78a60','#f5c57b','#638b73')]
moods=['happy','normal','sad','tired','surprise','focus','blink']
for i,(hair,shine,accent,cloth) in enumerate(palettes):
    for mood in moods:
        eyes=''
        for x in [99,157]:
            if mood in ['blink','happy']:
                eyes+=f'<path d="M{x-13} 128 Q{x} 113 {x+13} 128" fill="none" stroke="#4b3449" stroke-width="5" stroke-linecap="round"/>'
            elif mood=='tired':
                eyes+=f'<path d="M{x-13} 126 Q{x} 131 {x+13} 126" stroke="#4b3449" stroke-width="5" fill="none" stroke-linecap="round"/><ellipse cx="{x}" cy="133" rx="10" ry="4" fill="#b17a89" opacity=".5"/>'
            else:
                eyes+=f'<ellipse cx="{x}" cy="128" rx="12" ry="{17 if mood=="surprise" else 15}" fill="#fff9f0"/><ellipse cx="{x}" cy="129" rx="9" ry="13" fill="url(#iris)"/><ellipse cx="{x}" cy="130" rx="5.6" ry="9" fill="#342638"/><circle cx="{x-3}" cy="124" r="3.8" fill="white"/><circle cx="{x+4}" cy="133" r="1.8" fill="#fcf6dc"/>'
        if mood=='sad': mouth='<path d="M115 159 Q128 149 141 159" stroke="#99576a" stroke-width="4" fill="none" stroke-linecap="round"/><path d="M84 146 q-8 13 0 15 q8 -2 0 -15" fill="#9bd9ff"/>'
        elif mood=='surprise': mouth='<ellipse cx="128" cy="157" rx="9" ry="12" fill="#9f566b"/><ellipse cx="128" cy="162" rx="5" ry="4" fill="#ef91a0"/>'
        elif mood=='happy': mouth='<path d="M113 153 Q128 160 143 153 Q139 173 128 173 Q117 173 113 153" fill="#a6576c"/><path d="M119 165 Q128 159 137 165 Q134 172 128 172 Q123 172 119 165" fill="#ffacaa"/>'
        elif mood=='focus': mouth='<path d="M119 158 L137 158" fill="none" stroke="#9f5e69" stroke-width="3" stroke-linecap="round"/>'
        else: mouth='<path d="M118 154 Q128 164 138 154" fill="none" stroke="#a36071" stroke-width="4" stroke-linecap="round"/>'
        brow='M86 106 Q98 100 111 107 M145 107 Q157 100 170 106' if mood!='sad' else 'M86 111 Q99 110 111 102 M145 102 Q157 110 170 111'
        accessory=(
        '<path d="M55 93 L91 29 L146 24 L192 93 Q123 75 55 93" fill="#7851a0" stroke="#44335f" stroke-width="4"/><path d="M83 83 Q122 69 165 83" fill="none" stroke="#f6da97" stroke-width="8"/><circle cx="127" cy="61" r="10" fill="#ffdd93"/>'
        if i==0 else '<path d="M62 103 L57 65 Q128 23 199 65 L194 103 L177 82 L128 91 L79 82 Z" fill="#7794ad" stroke="#39435c" stroke-width="4"/><path d="M128 50 L128 81" stroke="#ffdda3" stroke-width="6"/>' if i==1 else
        '<path d="M57 82 Q128 36 199 82 L190 94 Q129 63 66 94 Z" fill="#cf9a5b" stroke="#765938" stroke-width="4"/><path d="M77 74 Q120 59 174 75" stroke="#f0d7a7" stroke-width="5" fill="none"/>' if i==2 else
        '<path d="M56 104 Q40 50 128 31 Q216 50 200 104 L176 71 L128 90 L80 71 Z" fill="#4b7568" stroke="#304d49" stroke-width="4"/>' if i==3 else
        '<path d="M185 79 q22 -29 35 -5 q-6 16 -21 14 q15 18 -3 24 q-16 -3 -17 -16 q-16 6 -18 -8 q10 -15 24 -9" fill="#e6acc7" stroke="#8f588b" stroke-width="3"/><circle cx="190" cy="86" r="6" fill="#ffe0a0"/>' if i==4 else
        '<path d="M54 104 Q46 78 66 65 Q92 47 123 61 L112 79 Q91 68 54 104" fill="#c6a365"/><path d="M166 60 q15 -17 28 2 q12 -13 23 -1 q-3 18 -19 22 q-14 10 -25 -2" fill="#f4c2c4" stroke="#c57b94" stroke-width="3"/>')
        svg=f'''<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
<defs><radialGradient id="bg"><stop stop-color="{accent}"/><stop offset="1" stop-color="#23374e"/></radialGradient><linearGradient id="skin" x2="0" y2="1"><stop stop-color="#fff1d8"/><stop offset="1" stop-color="#f0b4a2"/></linearGradient><linearGradient id="hair" x2=".7" y2="1"><stop stop-color="{shine}"/><stop offset="1" stop-color="{hair}"/></linearGradient><linearGradient id="iris" x2="0" y2="1"><stop stop-color="{hair}"/><stop offset="1" stop-color="{accent}"/></linearGradient><radialGradient id="blush"><stop stop-color="#eb8592" stop-opacity=".7"/><stop offset="1" stop-color="#eb8592" stop-opacity="0"/></radialGradient></defs>
<rect x="4" y="4" width="248" height="248" rx="44" fill="url(#bg)" stroke="{accent}" stroke-width="4"/>
<circle cx="43" cy="50" r="4" fill="#fff7cf"/><path d="M217 36 l3 9 9 3 -9 3 -3 9 -3 -9 -9 -3 9 -3Z" fill="#fff8d5"/>
<path d="M47 241 Q53 198 93 190 L162 190 Q204 200 210 241 L210 250 H47Z" fill="{cloth}" stroke="#3c344a" stroke-width="4"/>
<path d="M99 191 L128 228 L157 191" fill="{accent}" stroke="#f8e3c4" stroke-width="5"/>
<path d="M112 177 L111 201 Q128 211 145 201 L144 177" fill="url(#skin)" stroke="#c98280" stroke-width="3"/>
<path d="M54 99 Q39 44 85 31 Q129 9 174 31 Q213 49 202 116 L202 169 Q198 187 182 196 L166 166 L91 166 L73 197 Q52 180 54 140Z" fill="url(#hair)" stroke="#4e3855" stroke-width="4"/>
<ellipse cx="61" cy="136" rx="13" ry="18" fill="#f4bba8"/><ellipse cx="195" cy="136" rx="13" ry="18" fill="#f4bba8"/>
<path d="M66 101 Q71 62 128 63 Q185 62 190 101 L186 147 Q183 176 157 188 Q129 202 99 188 Q73 177 69 147Z" fill="url(#skin)" stroke="#d9988e" stroke-width="3"/>
<path d="M59 108 Q58 58 89 40 Q125 17 165 45 Q198 62 197 113 Q180 88 159 85 L139 103 L141 81 Q109 105 86 100 L92 85 Q70 96 59 108Z" fill="url(#hair)" stroke="#634458" stroke-width="3"/>
<path d="M81 67 Q114 39 148 54" stroke="{shine}" stroke-width="8" fill="none" stroke-linecap="round" opacity=".75"/>
<ellipse cx="91" cy="151" rx="17" ry="10" fill="url(#blush)"/><ellipse cx="165" cy="151" rx="17" ry="10" fill="url(#blush)"/>
<path d="{brow}" stroke="{hair}" stroke-width="3.8" fill="none" stroke-linecap="round"/>{eyes}
<path d="M126 143 Q123 149 128 150" fill="none" stroke="#d6938c" stroke-width="2.5" stroke-linecap="round"/>{mouth}{accessory}
<circle cx="128" cy="230" r="8" fill="#fbe6a2" stroke="#c59450" stroke-width="3"/>
</svg>'''
        (p/f'{i}_{mood}.svg').write_text(svg)

# Original portrait for the CC0 garden guardian: a cheerful blue long-eared creature.
for mood in moods:
    mouth = '<ellipse cx="128" cy="165" rx="11" ry="10" fill="#753f43"/>' if mood == 'surprise' else '<path d="M112 158 Q128 175 144 158" fill="none" stroke="#754d55" stroke-width="5" stroke-linecap="round"/>'
    eyes = ''.join(f'<path d="M{x-13} 130 Q{x} 117 {x+13} 130" fill="none" stroke="#173b51" stroke-width="6" stroke-linecap="round"/>' if mood in ('happy','blink','tired') else f'<ellipse cx="{x}" cy="125" rx="13" ry="19" fill="#f8f7e8"/><ellipse cx="{x}" cy="128" rx="7" ry="12" fill="#173b51"/>' for x in (100,156))
    (p/f'6_{mood}.svg').write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256"><rect x="4" y="4" width="248" height="248" rx="42" fill="#276751" stroke="#c7e9a6" stroke-width="4"/><circle cx="128" cy="128" r="100" fill="#9fce9f"/><path d="M75 107 Q39 23 68 18 Q101 14 108 100 M181 107 Q217 23 188 18 Q155 14 148 100" fill="#458dd5" stroke="#234d83" stroke-width="5"/><path d="M74 86 L69 34 L94 93 M182 86 L187 34 L162 93" fill="none" stroke="#e8b56d" stroke-width="9" stroke-linecap="round"/><ellipse cx="128" cy="215" rx="65" ry="40" fill="#458dd5"/><ellipse cx="128" cy="137" rx="69" ry="61" fill="#458dd5" stroke="#234d83" stroke-width="4"/><ellipse cx="128" cy="149" rx="53" ry="39" fill="#e8b56d"/>{eyes}<ellipse cx="128" cy="151" rx="8" ry="5" fill="#754d55"/>{mouth}<path d="M128 194 l14 13 -14 18 -14 -18z" fill="#ffda8d"/></svg>''')

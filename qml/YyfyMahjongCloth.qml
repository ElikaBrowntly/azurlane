// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Canvas {
    id: cloth
    required property bool felt
    onFeltChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset()
        const w = width, h = height
        if (!w || !h) return
        let seed = 379
        function random() {
            seed = (seed * 16807) % 2147483647
            return seed / 2147483647
        }
        function disk(x,y,r,color) {
            c.fillStyle = color
            c.beginPath()
            c.arc(x,y,r,0,Math.PI * 2)
            c.fill()
        }
        const glow = c.createRadialGradient(w*.38,h*.24,0,w*.38,h*.24,w*.7)
        glow.addColorStop(0, felt ? "#497e68" : "#39659a")
        glow.addColorStop(.53, felt ? "#1e5e4b" : "#263d68")
        glow.addColorStop(1, felt ? "#0d2722" : "#130f29")
        c.fillStyle = glow
        c.fillRect(0,0,w,h)
        if (felt) {
            for (let i = 0; i < 18000; i++) {
                c.fillStyle = i % 2 ? "rgba(255,255,225,.055)" : "rgba(2,25,8,.09)"
                c.fillRect(w*random(), h*random(), 1, 2)
            }
            return
        }
        const moonX = w*.328, moonY = h*.243
        const halo = c.createRadialGradient(moonX,moonY,0,moonX,moonY,h*.26)
        halo.addColorStop(0,"rgba(255,233,169,.93)")
        halo.addColorStop(.24,"rgba(242,189,143,.25)")
        halo.addColorStop(1,"rgba(130,190,240,0)")
        disk(moonX,moonY,h*.26,halo)
        disk(moonX,moonY,h*.043,"#fff1c3")
        for (let i=0; i<580; i++) {
            const x=w*random(), y=h*random()*.83, r=random()
            disk(x,y,r*1.3,"rgba(214,229,255,.6)")
            if (r>.96) {
                disk(x,y,6,"rgba(247,212,167,.1)")
                c.fillStyle="#f7dfae"
                c.fillRect(x-4,y-.5,8,1)
                c.fillRect(x-.5,y-4,1,8)
            }
        }
        for (let j=0; j<4; j++) {
            c.fillStyle=["#545487","#3e436e","#262b50","#161c39"][j]
            c.beginPath()
            c.moveTo(0,h)
            for (let i=0; i<=80; i++) {
                const x=i/80
                const y=.72+j*.085+.06*Math.sin(x*15+j*3)+.05*Math.cos(x*26+j)+.018*random()
                c.lineTo(w*x,h*y)
            }
            c.lineTo(w,h)
            c.fill()
        }
        for (let i=0; i<60; i++) {
            const x=w*random(), y=h*(.77+.23*random())
            disk(x,y,3+random()*6,"rgba(255,187,100,.11)")
            disk(x,y,random()*2.5,"#ffda91")
        }
    }
}

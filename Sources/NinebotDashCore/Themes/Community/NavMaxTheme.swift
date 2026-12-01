import Foundation

// @ninebot-theme
// id: navmax
// swiftCase: navMax
// kotlinCase: NAV_MAX
// tier: community
// order: 1020
// name: 领航视界
// shortTag: 导航最大化
// subtitle: 超大主导航视口 · 速度变色RJD · 紧凑多色底栏
// description: 导航最大化无框主题：放大主区域导航视口并融合暗角，右侧悬浮框下方展示无框速度动态变色发光 RJD 与连接状态及电压/航向罗盘胶囊，底部全宽紧凑排布车速、对齐标尺的整瓦功率、冰青手机电量与骑行时长、放大胎压与温度，以及绿橙交替的里程、极速、纵向G、峰值G、均速与峰值功率。
// author: @ninebotdash-user
// authorUrl: https://github.com/zyfzsi/NinebotDash
// appearance: dark
// brands: all
// screens: all
// entry: drawNavMaxTheme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: false

private struct NavMaxPalette {
    let black: DashColor
    let cyan: DashColor
    let cyanHi: DashColor
    let magenta: DashColor
    let gold: DashColor
    let amber: DashColor
    let amberHi: DashColor
    let coral: DashColor
    let emerald: DashColor
    let emeraldHi: DashColor
    let crimson: DashColor
    let crimsonHi: DashColor
    let white: DashColor
    let silver: DashColor
    let dim: DashColor
    let track: DashColor
}

private func makeNavMaxPalette() -> NavMaxPalette {
    return NavMaxPalette(
        black: rgba(0.0, 0.0, 0.0),
        cyan: rgba(0.0, 214.0, 255.0),
        cyanHi: rgba(128.0, 244.0, 255.0),
        magenta: rgba(244.0, 72.0, 224.0),
        gold: rgba(255.0, 196.0, 56.0),
        amber: rgba(255.0, 176.0, 32.0),
        amberHi: rgba(255.0, 214.0, 110.0),
        coral: rgba(255.0, 110.0, 64.0),
        emerald: rgba(16.0, 224.0, 148.0),
        emeraldHi: rgba(128.0, 255.0, 206.0),
        crimson: rgba(255.0, 42.0, 72.0),
        crimsonHi: rgba(255.0, 116.0, 134.0),
        white: rgba(248.0, 251.0, 255.0),
        silver: rgba(198.0, 210.0, 226.0),
        dim: rgba(138.0, 152.0, 174.0),
        track: rgba(24.0, 28.0, 38.0)
    )
}

private func buildDashPaletteFromNavMax(_ pal: NavMaxPalette) -> DashThemePalette {
    return DashThemePalette(
        isDark: true,
        bgPrimary: pal.black,
        surfaceFill: pal.track,
        surfaceStroke: withAlpha(pal.cyan, 0.30),
        trackFill: pal.track,
        textPrimary: pal.white,
        textSecondary: pal.silver,
        textMuted: pal.dim,
        accentPrimary: pal.cyan,
        accentSecondary: pal.amber,
        accentWarn: pal.amberHi,
        accentDanger: pal.crimsonHi,
        accentRegen: pal.emeraldHi
    )
}

private func navMaxTireAlert(pressureBar: Double?, tempC: Double?) -> Int {
    let p = pressureBar ?? 2.4
    let t = tempC ?? 25.0
    if (pressureBar != nil && (p < 1.55 || p > 3.35)) || (tempC != nil && t >= 62.0) {
        return 2
    }
    if (pressureBar != nil && (p < 1.85 || p > 3.10)) || (tempC != nil && t >= 52.0) {
        return 1
    }
    return 0
}

private func drawNavMaxSingleWheelTire(
    canvas: DashCanvas,
    x: Double,
    cy: Double,
    wheelTag: String,
    pressureBar: Double?,
    tempC: Double?,
    m: DashScaleMetrics,
    pal: NavMaxPalette,
    alpha: Double
) {
    let alertLv = navMaxTireAlert(pressureBar: pressureBar, tempC: tempC)
    let dotCol: DashColor
    let valCol: DashColor
    if alertLv == 2 {
        dotCol = pal.crimsonHi
        valCol = pal.crimsonHi
    } else if alertLv == 1 {
        dotCol = pal.amberHi
        valCol = pal.amberHi
    } else {
        dotCol = pal.cyan
        valCol = pal.white
    }

    let pStr = pressureBar != nil ? fmt1(pressureBar ?? 0.0) : "--"
    let tStr = tempC != nil ? "\(roundInt(tempC ?? 0.0))°C" : "--°C"

    let dotR = mPx(m, 3.2)
    canvas.fillCircle(cx: x + dotR, cy: cy, radius: dotR, color: withAlpha(dotCol, alpha))

    let tagX = x + dotR * 2.0 + mWx(m, 5.0)
    canvas.drawText(
        text: wheelTag,
        x: tagX,
        y: cy,
        size: mSp(m, 14.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(alertLv > 0 ? dotCol : pal.silver, alpha),
        align: DashTextAlign.left,
        monoDigits: true
    )

    let pX = tagX + mWx(m, 15.0)
    canvas.drawText(
        text: pStr,
        x: pX,
        y: cy,
        size: mSp(m, 17.5),
        weight: DashFontWeight.heavy,
        color: withAlpha(valCol, alpha),
        align: DashTextAlign.left,
        monoDigits: true
    )

    let barUnitX = pX + mWx(m, 31.0)
    canvas.drawText(
        text: "bar",
        x: barUnitX,
        y: cy + mHy(m, 1.0),
        size: mSp(m, 12.0),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.dim, alpha),
        align: DashTextAlign.left
    )

    let tempX = barUnitX + mWx(m, 25.0)
    let tempCol = (alertLv > 0 && (tempC ?? 25.0) >= 52.0) ? dotCol : pal.cyanHi
    canvas.drawText(
        text: tStr,
        x: tempX,
        y: cy,
        size: mSp(m, 17.5),
        weight: DashFontWeight.heavy,
        color: withAlpha(tempCol, alpha),
        align: DashTextAlign.left,
        monoDigits: true
    )
}

private func drawNavMaxFlushPowerWidget(
    canvas: DashCanvas,
    rect: DashRect,
    ctx: DashThemeContext,
    pal: NavMaxPalette
) {
    let m = ctx.metrics
    let pm = dClamp(ctx.fx.powerMix, 0.0, 1.0)
    let gm = dClamp(1.0 - ctx.fx.powerMix, 0.0, 1.0)
    let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac
    let fill = isRegen ? ctx.fx.loadRegenFrac : ctx.fx.loadOutFrac
    let redHot = isRegen ? 0.0 : dClamp((fill - 0.72) / 0.28, 0.0, 1.0)

    let valY = rect.minY + rect.height * 0.35
    let labelY = rect.minY + rect.height * 0.82
    let leftEdge = rect.minX
    let rightEdge = rect.maxX

    if pm > 0.02 {
        let w = ctx.s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
        let rw = roundInt(w)
        let valText = "\(rw)"
        let valColor = w < -40.0
            ? pal.emeraldHi
            : mixColor(mixColor(pal.cyanHi, pal.amberHi, dClamp((fill - 0.48) / 0.30, 0.0, 1.0)), pal.crimsonHi, redHot)
        let glowCol = w < -40.0 ? pal.emerald : mixColor(pal.cyan, pal.crimson, redHot)

        let isWide = (rw >= 1000) || (rw <= -100)
        let numSz = mSp(m, isWide ? 36.0 : 41.0)
        let unitSz = mSp(m, 15.0)

        canvas.drawText(
            text: valText,
            x: leftEdge,
            y: valY,
            size: numSz,
            weight: DashFontWeight.heavy,
            color: withAlpha(valColor, pm),
            align: DashTextAlign.left,
            monoDigits: true,
            glowColor: withAlpha(glowCol, 0.38 * pm),
            kern: -1.0
        )
        canvas.drawText(
            text: "W",
            x: rightEdge,
            y: valY + numSz * 0.14,
            size: unitSz,
            weight: DashFontWeight.heavy,
            color: withAlpha(pal.silver, pm),
            align: DashTextAlign.right
        )

        // 底部"实时功率"四字严格左右两端对齐上方 1620 的左边缘与 W 的右边缘
        let subTitle = w < -40.0 ? "动能回收" : "实时功率"
        let subColor = w < -40.0 ? pal.emeraldHi : mixColor(pal.cyanHi, pal.gold, 0.45)
        let chars = Array(subTitle)
        let charCount = chars.count
        let subSz = mSp(m, 14.5)
        if charCount >= 2 {
            let halfChar = subSz * 0.50
            let firstCenter = leftEdge + halfChar
            let lastCenter = rightEdge - halfChar
            let span = dMax(0.0, lastCenter - firstCenter)
            for idx in 0..<charCount {
                let t = toDouble(idx) / toDouble(charCount - 1)
                let cx = firstCenter + span * t
                canvas.drawText(
                    text: String(chars[idx]),
                    x: cx,
                    y: labelY,
                    size: subSz,
                    weight: DashFontWeight.heavy,
                    color: withAlpha(subColor, pm),
                    align: DashTextAlign.center
                )
            }
        }
    }

    if gm > 0.02 {
        let g = ctx.s.longitudinalG
        let gText = dAbs(g) < 0.03 ? "0.00" : fmtSigned2(g)
        let gColor = g < -0.04
            ? pal.crimsonHi
            : mixColor(pal.cyanHi, pal.amberHi, dClamp((fill - 0.5) / 0.5, 0.0, 1.0))
        let numSz = mSp(m, 34.0)
        let unitSz = mSp(m, 15.0)

        canvas.drawText(
            text: gText,
            x: leftEdge,
            y: valY,
            size: numSz,
            weight: DashFontWeight.heavy,
            color: withAlpha(gColor, gm),
            align: DashTextAlign.left,
            monoDigits: true,
            glowColor: withAlpha(g < -0.04 ? pal.crimson : pal.cyan, 0.35 * gm),
            kern: -0.6
        )
        canvas.drawText(
            text: "G",
            x: rightEdge,
            y: valY + numSz * 0.14,
            size: unitSz,
            weight: DashFontWeight.heavy,
            color: withAlpha(pal.silver, gm),
            align: DashTextAlign.right
        )

        let gTitle = g < -0.04 ? "减速制动" : "纵向加速"
        let gSubCol = g < -0.04 ? pal.crimsonHi : mixColor(pal.cyanHi, pal.gold, 0.45)
        let chars = Array(gTitle)
        let charCount = chars.count
        let subSz = mSp(m, 14.5)
        if charCount >= 2 {
            let halfChar = subSz * 0.50
            let firstCenter = leftEdge + halfChar
            let lastCenter = rightEdge - halfChar
            let span = dMax(0.0, lastCenter - firstCenter)
            for idx in 0..<charCount {
                let t = toDouble(idx) / toDouble(charCount - 1)
                let cx = firstCenter + span * t
                canvas.drawText(
                    text: String(chars[idx]),
                    x: cx,
                    y: labelY,
                    size: subSz,
                    weight: DashFontWeight.heavy,
                    color: withAlpha(gSubCol, gm),
                    align: DashTextAlign.center
                )
            }
        }
    }
}

private func navMaxEstWidth(_ text: String, fontSize: Double) -> Double {
    var units = 0.0
    for ch in text {
        if ch == " " || ch == "." || ch == ":" || ch == "·" || ch == "(" || ch == ")" || ch == "°" {
            units += 0.34
        } else if ch.isASCII {
            units += 0.56
        } else {
            units += 1.00
        }
    }
    return units * fontSize
}

public func drawNavMaxTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "navmax",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let pal = makeNavMaxPalette()
    let dashPal = buildDashPaletteFromNavMax(pal)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen

    // 1. 纯黑铺底并裁剪原生禁区
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height), color: pal.black)
    canvas.save()
    canvas.clipOutKeepouts()

    // 2. 导航最大化主视口：占据整个主自由区，严格避开顶栏与右侧原生悬浮框
    let bottomBarH = mHy(m, 118.0)
    let bottomBarTop = sp.height - bottomBarH - mHy(m, 10.0)
    let navTop = stage.workRect.minY + mHy(m, 2.0)
    let navH = dMax(mHy(m, 150.0), bottomBarTop - navTop - mHy(m, 10.0))

    let sideMargin = mWx(m, 14.0)
    let keepoutReserveW = dMax(mWx(m, 236.0), sp.width - stage.upperHeroSlot.rect.maxX + mWx(m, 12.0))
    let navW = dMax(mWx(m, 260.0), sp.width - keepoutReserveW - sideMargin)
    let navX = stage.navDockedLeft ? sideMargin : (sp.width - sideMargin - navW)

    let hugeNavSlot = SlotPlacement(
        rect: DashRect(x: navX, y: navTop, width: navW, height: navH),
        alpha: 1.0,
        scale: 1.0
    )
    drawNavViewportWidget(
        canvas: canvas,
        slot: hugeNavSlot,
        slideOffsetX: 0.0,
        ctx: ctx,
        pal: dashPal,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    // 3. 右侧悬浮框下方安全区：无框速度变色 RJD（在左） + 连接状态徽章（在右） + 实时电压/航向罗盘胶囊
    let rightZoneLeft = navX + navW + mWx(m, 10.0)
    let rightZoneRight = sp.width - sideMargin
    let rightZoneW = rightZoneRight - rightZoneLeft
    let rightZoneTop = dMax(stage.upperHeroSlot.rect.maxY + mHy(m, 8.0), mHy(m, 274.0))
    let rightZoneH = bottomBarTop - rightZoneTop - mHy(m, 8.0)

    if rightZoneW >= mWx(m, 90.0) && rightZoneH >= mHy(m, 34.0) {
        let badgeRowY = rightZoneTop + rightZoneH * 0.34
        let subRowY = rightZoneTop + rightZoneH * 0.78
        let src = sourceIndicator(s: s, darkStyle: true)

        // 右侧：连接状态徽章（圆点 + BLE/GPS/模拟）
        let badgeW = mWx(m, 64.0)
        let badgeH = mHy(m, 28.0)
        let badgeX = rightZoneRight - badgeW
        let badgeY = badgeRowY - badgeH * 0.5
        let badgePath = DashPath()
        badgePath.addRoundedRect(DashRect(x: badgeX, y: badgeY, width: badgeW, height: badgeH), badgeH * 0.5)
        canvas.fillPath(path: badgePath, color: rgba(20.0, 26.0, 36.0, 0.92))
        canvas.strokePath(path: badgePath, color: withAlpha(src.color, 0.52), lineWidth: mLine(m, 1.4), cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)

        canvas.fillCircle(cx: badgeX + mWx(m, 14.0), cy: badgeRowY, radius: mPx(m, 4.2), color: src.color)
        canvas.drawText(
            text: src.label,
            x: badgeX + mWx(m, 23.0),
            y: badgeRowY + mHy(m, 0.5),
            size: mSp(m, 12.5),
            weight: DashFontWeight.heavy,
            color: pal.white,
            align: DashTextAlign.left,
            monoDigits: true
        )

        // 左侧：放大无框速度动态变色发光 RJD
        // 低速(0~45%): 冰青 -> 霓虹紫 -> 琥珀金 过渡到 珊瑚橙 -> 琥珀金 -> 烈焰红
        // 高速(45~100%): 烈焰橙红 -> 猩红脉冲
        let spdFrac = dClamp(ctx.fx.speedFrac, 0.0, 1.0)
        let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac

        let colR: DashColor
        let colJ: DashColor
        let colD: DashColor
        if isRegen {
            colR = pal.cyanHi
            colJ = pal.emeraldHi
            colD = pal.emerald
        } else if spdFrac < 0.45 {
            let t = dClamp(spdFrac / 0.45, 0.0, 1.0)
            colR = mixColor(pal.cyanHi, pal.coral, t)
            colJ = mixColor(pal.magenta, pal.amberHi, t)
            colD = mixColor(pal.gold, pal.crimsonHi, t)
        } else {
            let t = dClamp((spdFrac - 0.45) / 0.55, 0.0, 1.0)
            colR = mixColor(pal.coral, pal.amberHi, t)
            colJ = mixColor(pal.amberHi, pal.crimson, t)
            colD = mixColor(pal.crimsonHi, pal.crimson, t)
        }
        let glowBoost = 0.48 + spdFrac * 0.34

        let rjdRightX = badgeX - mWx(m, 10.0)
        let rjdFontSz = dMin(mSp(m, 28.0), dMax(mSp(m, 18.0), (rjdRightX - rightZoneLeft) * 0.34))
        let rjdCharW = rjdFontSz * 0.62
        let rjdTotalW = rjdCharW * 3.0
        let rjdStartX = dMax(rightZoneLeft, rjdRightX - rjdTotalW)

        canvas.drawText(
            text: "R",
            x: rjdStartX + rjdCharW * 0.5,
            y: badgeRowY,
            size: rjdFontSz,
            weight: DashFontWeight.heavy,
            color: colR,
            align: DashTextAlign.center,
            monoDigits: false,
            glowColor: withAlpha(colR, glowBoost),
            skew: 0.09
        )
        canvas.drawText(
            text: "J",
            x: rjdStartX + rjdCharW * 1.5,
            y: badgeRowY,
            size: rjdFontSz,
            weight: DashFontWeight.heavy,
            color: colJ,
            align: DashTextAlign.center,
            monoDigits: false,
            glowColor: withAlpha(colJ, glowBoost),
            skew: 0.09
        )
        canvas.drawText(
            text: "D",
            x: rjdStartX + rjdCharW * 2.5,
            y: badgeRowY,
            size: rjdFontSz,
            weight: DashFontWeight.heavy,
            color: colD,
            align: DashTextAlign.center,
            monoDigits: false,
            glowColor: withAlpha(colD, glowBoost),
            skew: 0.09
        )

        // RJD + BLE 下方美化胶囊栏：实时电压 + 航向罗盘（如 73.9V · NE 42°）
        let pillH = mHy(m, 24.0)
        let pillRect = DashRect(x: rightZoneLeft, y: subRowY - pillH * 0.5, width: rightZoneW, height: pillH)
        let pillPath = DashPath()
        pillPath.addRoundedRect(pillRect, pillH * 0.5)
        canvas.fillPath(path: pillPath, color: rgba(16.0, 22.0, 32.0, 0.90))
        canvas.strokePath(path: pillPath, color: withAlpha(pal.gold, 0.36), lineWidth: mLine(m, 1.2), cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)

        let deg = iMax(0, roundInt(s.headingDegrees)) % 360
        let compassStr = "\(s.compassLabel) \(deg)°"
        if let vt = ctx.battery.voltageText {
            let midDivX = pillRect.x + pillRect.width * 0.46
            canvas.drawText(
                text: vt,
                x: midDivX - mWx(m, 7.0),
                y: subRowY,
                size: mSp(m, 13.0),
                weight: DashFontWeight.heavy,
                color: pal.cyanHi,
                align: DashTextAlign.right,
                monoDigits: true
            )
            canvas.fillCircle(cx: midDivX, cy: subRowY, radius: mPx(m, 1.8), color: withAlpha(pal.dim, 0.7))
            canvas.drawText(
                text: compassStr,
                x: midDivX + mWx(m, 7.0),
                y: subRowY,
                size: mSp(m, 13.0),
                weight: DashFontWeight.heavy,
                color: pal.amberHi,
                align: DashTextAlign.left,
                monoDigits: true
            )
        } else {
            canvas.drawText(
                text: compassStr,
                x: pillRect.midX,
                y: subRowY,
                size: mSp(m, 13.0),
                weight: DashFontWeight.heavy,
                color: pal.amberHi,
                align: DashTextAlign.center,
                monoDigits: true
            )
        }
    }

    // 4. 底部全宽紧凑多色遥测栏
    let barY = bottomBarTop
    let barBottom = sp.height - mHy(m, 10.0)
    let barMidY = (barY + barBottom) * 0.5

    canvas.drawLine(
        x1: sideMargin,
        y1: barY,
        x2: sp.width - sideMargin,
        y2: barY,
        color: withAlpha(pal.cyan, 0.28),
        width: mLine(m, 1.5),
        cap: DashLineCap.round
    )

    // 4A. 左侧紧凑实时车速 + 放大 km/h
    let speedColX = sideMargin
    let speedColW = mWx(m, 158.0)
    let speedInt = iMax(0, roundInt(s.speedKmh))
    let speedText = "\(speedInt)"
    let speedPt = mSp(m, strLen(speedText) >= 3 ? 56.0 : 66.0)
    let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac
    let speedColor = isRegen
        ? pal.emeraldHi
        : mixColor(pal.cyanHi, pal.amberHi, ctx.fx.redlineGlow * 0.72)

    let speedRightX = speedColX + mWx(m, 98.0)
    canvas.drawText(
        text: speedText,
        x: speedRightX,
        y: barMidY + mHy(m, 1.0),
        size: speedPt,
        weight: DashFontWeight.heavy,
        color: speedColor,
        align: DashTextAlign.right,
        monoDigits: true,
        glowColor: withAlpha(isRegen ? pal.emerald : pal.cyan, 0.30)
    )
    canvas.drawText(
        text: "km/h",
        x: speedRightX + mWx(m, 6.0),
        y: barMidY + mHy(m, 12.0),
        size: mSp(m, 16.5),
        weight: DashFontWeight.heavy,
        color: pal.cyan,
        align: DashTextAlign.left,
        monoDigits: false
    )

    // 4B. 紧邻车速的整瓦功率 / G值模块（"实时功率"四字严格左右对齐上方 1620 与 W）
    let loadX = speedColX + speedColW + mWx(m, 8.0)
    let loadW = mWx(m, 118.0)
    let flushLoadRect = DashRect(
        x: loadX,
        y: barY + mHy(m, 10.0),
        width: loadW,
        height: barBottom - barY - mHy(m, 14.0)
    )
    drawNavMaxFlushPowerWidget(canvas: canvas, rect: flushLoadRect, ctx: ctx, pal: pal)

    // 纵向细分割线
    let divX = loadX + loadW + mWx(m, 14.0)
    canvas.drawLine(
        x1: divX,
        y1: barY + mHy(m, 14.0),
        x2: divX,
        y2: barBottom - mHy(m, 10.0),
        color: withAlpha(pal.magenta, 0.32),
        width: mLine(m, 1.5),
        cap: DashLineCap.round
    )

    // 4C. 右半部双行紧凑多色无框遥测
    let infoLeftX = divX + mWx(m, 14.0)
    let infoRightX = sp.width - sideMargin
    let row1Y = barY + (barBottom - barY) * 0.30
    let row2Y = barY + (barBottom - barY) * 0.74

    // 第1行左侧：手机电量 + 骑行时长（与左侧主车速一致的冰青亮色）
    let phoneBatSlot = formatSingleMetric(kind: MetricKind.phoneBattery, ctx: ctx, pal: dashPal)
    let phoneBatText = phoneBatSlot.isPlaceholder
        ? "手机电量 --"
        : "手机电量 \(phoneBatSlot.value)\(phoneBatSlot.unit)"
    let row1LeftText = "\(phoneBatText) · 骑行时长 \(s.formattedDuration)"

    canvas.drawText(
        text: row1LeftText,
        x: infoLeftX,
        y: row1Y,
        size: mSp(m, 16.5),
        weight: DashFontWeight.heavy,
        color: pal.cyanHi,
        align: DashTextAlign.left,
        monoDigits: true
    )

    // 第1行右侧：放大前后轮胎压与同字号温度
    let tpAlpha = dClamp(ctx.fx.tireMix, 0.0, 1.0)
    if tpAlpha > 0.02 {
        let tp = ctx.effectiveTires
        let wheelW = mWx(m, 118.0)
        let wheelGap = mWx(m, 10.0)
        let rearX = infoRightX - wheelW
        let frontX = rearX - wheelGap - wheelW
        drawNavMaxSingleWheelTire(
            canvas: canvas,
            x: frontX,
            cy: row1Y,
            wheelTag: "F",
            pressureBar: tp.frontPressureBar,
            tempC: tp.frontTemperatureC,
            m: m,
            pal: pal,
            alpha: tpAlpha
        )
        drawNavMaxSingleWheelTire(
            canvas: canvas,
            x: rearX,
            cy: row1Y,
            wheelTag: "R",
            pressureBar: tp.rearPressureBar,
            tempC: tp.rearTemperatureC,
            m: m,
            pal: pal,
            alpha: tpAlpha
        )
    }

    // 第2行：绿橙绿橙绿橙 6段交替高亮（里程[绿] · 极速[橙] · 纵G[绿] · (峰)[橙] · 均速[绿] · 峰W[橙]）
    let tripSlot = formatSingleMetric(kind: MetricKind.tripDistance, ctx: ctx, pal: dashPal)
    let maxSlot = formatSingleMetric(kind: MetricKind.maxSpeed, ctx: ctx, pal: dashPal)
    let avgSlot = formatSingleMetric(kind: MetricKind.avgSpeed, ctx: ctx, pal: dashPal)
    let gValStr = dAbs(s.longitudinalG) < 0.03 ? "0.00" : fmtSigned2(s.longitudinalG)
    let gPeakStr = fmt2(ctx.fx.gPeak)
    let pkInt = roundInt(dMax(s.peakPowerWatts, dMax(0.0, s.vehiclePowerWatts ?? 0.0)))

    let seg1 = "里程 \(tripSlot.value)\(tripSlot.unit)"
    let seg2 = "极速 \(maxSlot.value)"
    let seg3 = "纵G \(gValStr)G"
    let seg4 = "(峰 \(gPeakStr)G)"
    let seg5 = "均速 \(avgSlot.value)"
    let seg6 = pkInt >= 50 ? "峰 \(pkInt)W" : ""

    let row2Sz = mSp(m, 14.5)
    let dotSep = " · "
    let dotW = navMaxEstWidth(dotSep, fontSize: row2Sz)
    var curX = infoLeftX

    // 1. 里程（绿）
    canvas.drawText(text: seg1, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.emeraldHi, align: DashTextAlign.left, monoDigits: true)
    curX += navMaxEstWidth(seg1, fontSize: row2Sz)
    canvas.drawText(text: dotSep, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.bold, color: pal.dim, align: DashTextAlign.left)
    curX += dotW

    // 2. 极速（橙）
    canvas.drawText(text: seg2, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.left, monoDigits: true)
    curX += navMaxEstWidth(seg2, fontSize: row2Sz)
    canvas.drawText(text: dotSep, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.bold, color: pal.dim, align: DashTextAlign.left)
    curX += dotW

    // 3. 纵G（绿）
    canvas.drawText(text: seg3, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.emeraldHi, align: DashTextAlign.left, monoDigits: true)
    curX += navMaxEstWidth(seg3, fontSize: row2Sz) + mWx(m, 4.0)

    // 4. (峰 G)（橙）
    canvas.drawText(text: seg4, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.left, monoDigits: true)

    // 右侧对齐：均速（绿） · 峰W（橙）
    if !seg6.isEmpty {
        canvas.drawText(text: seg6, x: infoRightX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.right, monoDigits: true)
        let seg6RightReserve = navMaxEstWidth(seg6, fontSize: row2Sz)
        let dotRightX = infoRightX - seg6RightReserve
        canvas.drawText(text: dotSep, x: dotRightX, y: row2Y, size: row2Sz, weight: DashFontWeight.bold, color: pal.dim, align: DashTextAlign.right)
        let seg5RightX = dotRightX - dotW
        canvas.drawText(text: seg5, x: seg5RightX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.emeraldHi, align: DashTextAlign.right, monoDigits: true)
    } else {
        canvas.drawText(text: seg5, x: infoRightX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.emeraldHi, align: DashTextAlign.right, monoDigits: true)
    }

    canvas.restore()
}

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
// description: 导航最大化无框主题：放大主区域导航视口并融合暗角，右侧悬浮框下方居中均布无框速度动态变色发光 RJD 与自适应连接状态徽章（BLE 实时 / GPS ±35）及电压/航向罗盘胶囊，底部全宽紧凑排布车速、对齐标尺的整瓦功率、冰青手机电量与骑行时长、放大胎压与温度，以及绿橙交替的里程、极速、纵向G、峰值G、均速与峰值功率。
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

private func drawNavMaxLeadArrow(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    radius: Double,
    angleRad: Double,
    color: DashColor,
    glowColor: DashColor
) {
    let r = dMax(4.0, radius)
    let cosA = Foundation.cos(angleRad)
    let sinA = Foundation.sin(angleRad)
    let perpX = -sinA
    let perpY = cosA

    let tipX = cx + cosA * r
    let tipY = cy + sinA * r
    let baseCenterX = cx - cosA * (r * 0.72)
    let baseCenterY = cy - sinA * (r * 0.72)
    let wingHalf = r * 0.68
    let notchX = cx - cosA * (r * 0.22)
    let notchY = cy - sinA * (r * 0.22)

    let leftWingX = baseCenterX + perpX * wingHalf
    let leftWingY = baseCenterY + perpY * wingHalf
    let rightWingX = baseCenterX - perpX * wingHalf
    let rightWingY = baseCenterY - perpY * wingHalf

    let arrowPath = DashPath()
    arrowPath.moveTo(tipX, tipY)
    arrowPath.lineTo(rightWingX, rightWingY)
    arrowPath.lineTo(notchX, notchY)
    arrowPath.lineTo(leftWingX, leftWingY)
    arrowPath.close()

    canvas.save()
    canvas.setShadow(blur: 8.0, color: glowColor)
    canvas.fillPath(path: arrowPath, color: color)
    canvas.restore()
}

private func navMaxLeadArrowAngleRad(ctx: DashThemeContext) -> Double {
    let pi = Double.pi
    let nav = ctx.effectiveNav
    let active = nav.status == NavigationStatus.navigating
        || nav.status == NavigationStatus.rerouting
        || nav.status == NavigationStatus.arrived
    if active {
        if nav.hasNextTurnPoint && (dAbs(nav.nextTurnX) > 0.5 || dAbs(nav.nextTurnY) > 0.5) {
            return Foundation.atan2(nav.nextTurnY, nav.nextTurnX) + (pi * 0.5)
        }
        switch nav.maneuver {
        case NavigationManeuver.left:
            return -pi * 0.5
        case NavigationManeuver.right:
            return pi * 0.5
        case NavigationManeuver.slightLeft:
            return -pi * 0.25
        case NavigationManeuver.slightRight:
            return pi * 0.25
        case NavigationManeuver.sharpLeft:
            return -pi * 0.72
        case NavigationManeuver.sharpRight:
            return pi * 0.72
        case NavigationManeuver.uTurn:
            return pi
        default:
            return 0.0
        }
    }
    let headingNorm = ((ctx.s.headingDegrees.truncatingRemainder(dividingBy: 360.0)) + 360.0).truncatingRemainder(dividingBy: 360.0)
    let signedDeg = headingNorm > 180.0 ? headingNorm - 360.0 : headingNorm
    return dClamp(signedDeg, -45.0, 45.0) * (pi / 180.0) * 0.35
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
            units += 0.38
        } else if ch == "+" || ch == "-" || ch == "±" {
            units += 0.62
        } else if ch.isASCII {
            units += 0.60
        } else {
            units += 1.04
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

    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height), color: pal.black)
    canvas.save()
    canvas.clipOutKeepouts()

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
        frameStyle: NavFrameStyle.seamlessVignette,
        brightMapBackdrop: ctx.effectiveNav.brightMapBackdrop
    )

    // 3. 右侧悬浮框下方安全区：RJD 与自适应连接状态徽章（BLE 实时 / GPS ±35）整体居中均衡分布
    let rightZoneLeft = navX + navW + mWx(m, 10.0)
    let rightZoneRight = sp.width - sideMargin
    let rightZoneW = rightZoneRight - rightZoneLeft
    let rightZoneTop = dMax(stage.upperHeroSlot.rect.maxY + mHy(m, 8.0), mHy(m, 274.0))
    let rightZoneH = bottomBarTop - rightZoneTop - mHy(m, 8.0)

    if rightZoneW >= mWx(m, 90.0) && rightZoneH >= mHy(m, 34.0) {
        let badgeRowY = rightZoneTop + rightZoneH * 0.34
        let subRowY = rightZoneTop + rightZoneH * 0.78
        let src = sourceIndicator(s: s, darkStyle: true)

        // 先根据完整文案（如 "BLE 实时"、"GPS ±35"）精确计算徽章宽度，避免溢出右侧边界
        let badgeFontSz = mSp(m, 11.5)
        let dotR = mPx(m, 3.8)
        let badgeLeftPad = mWx(m, 10.0)
        let dotToTextGap = mWx(m, 5.0)
        let badgeRightPad = mWx(m, 10.0)
        let labelTextW = navMaxEstWidth(src.label, fontSize: badgeFontSz)
        let rawBadgeW = badgeLeftPad + dotR * 2.0 + dotToTextGap + labelTextW + badgeRightPad
        let badgeW = dMin(rightZoneW * 0.54, dMax(mWx(m, 64.0), rawBadgeW))
        let badgeH = mHy(m, 27.0)

        // RJD 字体宽度与间距
        let midGap = mWx(m, 10.0)
        let availForRjd = dMax(mWx(m, 46.0), rightZoneW - badgeW - midGap - mWx(m, 8.0))
        let rjdFontSz = dMin(mSp(m, 27.0), dMax(mSp(m, 17.0), availForRjd * 0.42))
        let rjdCharW = rjdFontSz * 0.64
        let rjdTotalW = rjdCharW * 3.0

        // 将 [RJD] + [midGap] + [Badge] 作为一个整体在 rightZone 内水平居中，左右留白完全均等
        let groupTotalW = rjdTotalW + midGap + badgeW
        let groupStartX = rightZoneLeft + dMax(0.0, (rightZoneW - groupTotalW) * 0.5)

        // 右侧无边框状态指示（靠右对齐，无绿色框）
        let statusFontSz = mSp(m, 11.5)
        let statusTextW = navMaxEstWidth(src.label, fontSize: statusFontSz)
        let statusBlockW = dotR * 2.0 + dotToTextGap + statusTextW
        let statusLeftX = rightZoneRight - statusBlockW
        canvas.fillCircle(cx: statusLeftX + dotR, cy: badgeRowY, radius: dotR, color: src.color)
        canvas.drawText(
            text: src.label,
            x: rightZoneRight,
            y: badgeRowY + mHy(m, 0.5),
            size: statusFontSz,
            weight: DashFontWeight.heavy,
            color: pal.white,
            align: DashTextAlign.right,
            monoDigits: true
        )

        // 左侧 R · J · D 按 0..40 km/h 区间映射渐变（即便能开到 50 km/h，40 km/h 即进入烈焰红极速段，30~35 km/h 左右明显金黄）：冰青(128,244,255) → 金黄(255,196,56) → 烈焰红(255,116,134)；偏航洋红(244,72,224)；回收/到达电光紫(176,108,255)
        let isRerouting = ctx.effectiveNav.status == NavigationStatus.rerouting
        let isArrived = ctx.effectiveNav.status == NavigationStatus.arrived
        let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac
        let isNavigating = ctx.effectiveNav.status == NavigationStatus.navigating

        let electricPurple = rgba(176.0, 108.0, 255.0)
        let rawSpeed = dMax(0.0, s.speedKmh)
        let cap40Frac = rawSpeed > 0.1 ? dClamp(rawSpeed / 40.0, 0.0, 1.0) : dClamp(ctx.fx.speedFrac, 0.0, 1.0)
        let easedT = cap40Frac * cap40Frac * (3.0 - 2.0 * cap40Frac)

        let unifiedRjdColor: DashColor
        if isRerouting {
            unifiedRjdColor = pal.magenta
        } else if isArrived {
            unifiedRjdColor = electricPurple
        } else if isRegen && rawSpeed < 12.0 {
            unifiedRjdColor = electricPurple
        } else if easedT < 0.40 {
            let u = dClamp(easedT / 0.40, 0.0, 1.0)
            unifiedRjdColor = mixColor(pal.cyanHi, pal.gold, u)
        } else {
            let u = dClamp((easedT - 0.40) / 0.60, 0.0, 1.0)
            unifiedRjdColor = mixColor(pal.gold, pal.crimsonHi, u)
        }

        let arrowColor: DashColor
        if isRerouting {
            arrowColor = pal.magenta
        } else if isArrived {
            arrowColor = electricPurple
        } else if isNavigating {
            arrowColor = mixColor(pal.cyanHi, unifiedRjdColor, 0.80)
        } else {
            arrowColor = unifiedRjdColor
        }

        let glowBoost = 0.45 + cap40Frac * 0.38
        let rjdGlow = withAlpha(unifiedRjdColor, glowBoost)
        let arrowGlow = withAlpha(arrowColor, dMin(0.92, glowBoost + 0.10))

        let rjdLeftX = rightZoneLeft + mWx(m, 2.0)
        let rjdRightX = statusLeftX - mWx(m, 12.0)
        let rjdSpanW = dMax(mWx(m, 54.0), rjdRightX - rjdLeftX)
        let arrowRjdFontSz = dMin(mSp(m, 25.0), dMax(mSp(m, 17.5), rjdSpanW * 0.24))
        let halfChar = arrowRjdFontSz * 0.34

        let posR = rjdLeftX + halfChar
        let posD = rjdRightX - halfChar
        let posJ = (posR + posD) * 0.5
        let sep1X = (posR + posJ) * 0.5
        let sep2X = (posJ + posD) * 0.5
        let arrowAngleRad = navMaxLeadArrowAngleRad(ctx: ctx)
        let arrowRadius = dMin(mPx(m, 7.2), dMax(mPx(m, 4.8), (posJ - posR) * 0.24))

        canvas.drawText(text: "R", x: posR, y: badgeRowY, size: arrowRjdFontSz, weight: DashFontWeight.heavy, color: unifiedRjdColor, align: DashTextAlign.center, monoDigits: false, glowColor: rjdGlow, skew: 0.09)
        drawNavMaxLeadArrow(canvas: canvas, cx: sep1X, cy: badgeRowY, radius: arrowRadius, angleRad: arrowAngleRad, color: arrowColor, glowColor: arrowGlow)
        canvas.drawText(text: "J", x: posJ, y: badgeRowY, size: arrowRjdFontSz, weight: DashFontWeight.heavy, color: unifiedRjdColor, align: DashTextAlign.center, monoDigits: false, glowColor: rjdGlow, skew: 0.09)
        drawNavMaxLeadArrow(canvas: canvas, cx: sep2X, cy: badgeRowY, radius: arrowRadius, angleRad: arrowAngleRad, color: arrowColor, glowColor: arrowGlow)
        canvas.drawText(text: "D", x: posD, y: badgeRowY, size: arrowRjdFontSz, weight: DashFontWeight.heavy, color: unifiedRjdColor, align: DashTextAlign.center, monoDigits: false, glowColor: rjdGlow, skew: 0.09)

        // RJD + 状态徽章下方胶囊条：实时电压 + 航向罗盘（无电压时居中显示航向罗盘）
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
            canvas.drawText(text: vt, x: midDivX - mWx(m, 7.0), y: subRowY, size: mSp(m, 13.0), weight: DashFontWeight.heavy, color: pal.cyanHi, align: DashTextAlign.right, monoDigits: true)
            canvas.fillCircle(cx: midDivX, cy: subRowY, radius: mPx(m, 1.8), color: withAlpha(pal.dim, 0.7))
            canvas.drawText(text: compassStr, x: midDivX + mWx(m, 7.0), y: subRowY, size: mSp(m, 13.0), weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.left, monoDigits: true)
        } else {
            canvas.drawText(text: compassStr, x: pillRect.midX, y: subRowY, size: mSp(m, 13.0), weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.center, monoDigits: true)
        }
    }

    // 4. 底部全宽紧凑多色遥测栏
    let barY = bottomBarTop
    let barBottom = sp.height - mHy(m, 10.0)
    let barMidY = (barY + barBottom) * 0.5

    canvas.drawLine(x1: sideMargin, y1: barY, x2: sp.width - sideMargin, y2: barY, color: withAlpha(pal.cyan, 0.28), width: mLine(m, 1.5), cap: DashLineCap.round)

    let speedColX = sideMargin
    let speedColW = mWx(m, 158.0)
    let speedInt = iMax(0, roundInt(s.speedKmh))
    let speedText = "\(speedInt)"
    let speedPt = mSp(m, strLen(speedText) >= 3 ? 56.0 : 66.0)
    let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac
    let speedColor = isRegen ? pal.emeraldHi : mixColor(pal.cyanHi, pal.amberHi, ctx.fx.redlineGlow * 0.72)

    let speedRightX = speedColX + mWx(m, 98.0)
    canvas.drawText(text: speedText, x: speedRightX, y: barMidY + mHy(m, 1.0), size: speedPt, weight: DashFontWeight.heavy, color: speedColor, align: DashTextAlign.right, monoDigits: true, glowColor: withAlpha(isRegen ? pal.emerald : pal.cyan, 0.30))
    canvas.drawText(text: "km/h", x: speedRightX + mWx(m, 6.0), y: barMidY + mHy(m, 12.0), size: mSp(m, 16.5), weight: DashFontWeight.heavy, color: pal.cyan, align: DashTextAlign.left, monoDigits: false)

    let loadX = speedColX + speedColW + mWx(m, 8.0)
    let loadW = mWx(m, 118.0)
    let flushLoadRect = DashRect(x: loadX, y: barY + mHy(m, 10.0), width: loadW, height: barBottom - barY - mHy(m, 14.0))
    drawNavMaxFlushPowerWidget(canvas: canvas, rect: flushLoadRect, ctx: ctx, pal: pal)

    let divX = loadX + loadW + mWx(m, 14.0)
    canvas.drawLine(x1: divX, y1: barY + mHy(m, 14.0), x2: divX, y2: barBottom - mHy(m, 10.0), color: withAlpha(pal.magenta, 0.32), width: mLine(m, 1.5), cap: DashLineCap.round)

    let infoLeftX = divX + mWx(m, 14.0)
    let infoRightX = sp.width - sideMargin
    let row1Y = barY + (barBottom - barY) * 0.30
    let row2Y = barY + (barBottom - barY) * 0.74

    let phoneBatSlot = formatSingleMetric(kind: MetricKind.phoneBattery, ctx: ctx, pal: dashPal)
    let phoneBatText = phoneBatSlot.isPlaceholder ? "手机电量 --" : "手机电量 \(phoneBatSlot.value)\(phoneBatSlot.unit)"
    let row1LeftText = "\(phoneBatText) · 骑行时长 \(s.formattedDuration)"

    canvas.drawText(text: row1LeftText, x: infoLeftX, y: row1Y, size: mSp(m, 16.5), weight: DashFontWeight.heavy, color: pal.cyanHi, align: DashTextAlign.left, monoDigits: true)

    let tpAlpha = dClamp(ctx.fx.tireMix, 0.0, 1.0)
    if tpAlpha > 0.02 {
        let tp = ctx.effectiveTires
        let wheelW = mWx(m, 118.0)
        let wheelGap = mWx(m, 10.0)
        let rearX = infoRightX - wheelW
        let frontX = rearX - wheelGap - wheelW
        drawNavMaxSingleWheelTire(canvas: canvas, x: frontX, cy: row1Y, wheelTag: "F", pressureBar: tp.frontPressureBar, tempC: tp.frontTemperatureC, m: m, pal: pal, alpha: tpAlpha)
        drawNavMaxSingleWheelTire(canvas: canvas, x: rearX, cy: row1Y, wheelTag: "R", pressureBar: tp.rearPressureBar, tempC: tp.rearTemperatureC, m: m, pal: pal, alpha: tpAlpha)
    }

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

    let row2Sz = mSp(m, 14.2)
    let dotSep = " · "
    let dotW = navMaxEstWidth(dotSep, fontSize: row2Sz)
    var curX = infoLeftX

    canvas.drawText(text: seg1, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.emeraldHi, align: DashTextAlign.left, monoDigits: true)
    curX += navMaxEstWidth(seg1, fontSize: row2Sz)
    canvas.drawText(text: dotSep, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.bold, color: pal.dim, align: DashTextAlign.left)
    curX += dotW

    canvas.drawText(text: seg2, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.left, monoDigits: true)
    curX += navMaxEstWidth(seg2, fontSize: row2Sz)
    canvas.drawText(text: dotSep, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.bold, color: pal.dim, align: DashTextAlign.left)
    curX += dotW

    canvas.drawText(text: seg3, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.emeraldHi, align: DashTextAlign.left, monoDigits: true)
    curX += navMaxEstWidth(seg3, fontSize: row2Sz) + mWx(m, 9.0)

    canvas.drawText(text: seg4, x: curX, y: row2Y, size: row2Sz, weight: DashFontWeight.heavy, color: pal.amberHi, align: DashTextAlign.left, monoDigits: true)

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

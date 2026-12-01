import Foundation

// @ninebot-theme
// id: navmax
// swiftCase: navMax
// kotlinCase: NAV_MAX
// tier: community
// order: 1020
// name: 领航视界
// shortTag: 导航最大化
// subtitle: 大面积导航视口 · 紧凑车速功率 · 避开右侧禁区
// description: 导航最大化无框主题：放大左侧/主区域导航视口并融合暗角，压缩车速与整瓦功率/纵向G值到精简区域，避开顶部与右侧原生遮挡区，按需展示胎压、电量、续航与极速。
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
    let amber: DashColor
    let amberHi: DashColor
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
        amber: rgba(255.0, 176.0, 32.0),
        amberHi: rgba(255.0, 214.0, 110.0),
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

    // 2. 导航优先大视口：在主自由区（避开顶部与右侧禁区）扩展导航视口
    let navMaxW = dMax(mPx(m, 340.0), dMin(stage.workRect.width * 0.66, sp.width - mPx(m, 236.0)))
    let navMaxH = dMax(mPx(m, 210.0), stage.midLoadSlot.rect.minY - stage.workRect.minY - mHy(m, 8.0))
    let navMaxX = stage.navDockedLeft ? stage.workRect.minX : (stage.workRect.maxX - navMaxW)
    let expandedNavRect = DashRect(
        x: navMaxX,
        y: stage.workRect.minY,
        width: navMaxW,
        height: navMaxH
    )
    let expandedNavSlot = DashLayoutSlot(rect: expandedNavRect, visible: true, scale: 1.0)
    drawNavViewportWidget(
        canvas: canvas,
        slot: expandedNavSlot,
        slideOffsetX: stage.navSlideOffsetX,
        ctx: ctx,
        pal: dashPal,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    // 3. 右侧紧凑车速与功率/G值区（严格落在 x < 616 或 y >= 268 安全区，避开右悬浮框禁区）
    let rightPaneX = expandedNavRect.maxX + mWx(m, 14.0)
    let rightPaneW = dMax(mPx(m, 150.0), stage.workRect.maxX - rightPaneX)
    let speedTopY = stage.workRect.minY + mHy(m, 18.0)

    let clockSlot = formatSingleMetric(kind: MetricKind.clock, ctx: ctx, pal: dashPal)
    canvas.drawText(
        text: clockSlot.value,
        x: rightPaneX + rightPaneW * 0.5,
        y: speedTopY,
        size: mSp(m, 18.0),
        weight: DashFontWeight.heavy,
        color: pal.silver,
        align: DashTextAlign.center,
        monoDigits: true
    )

    let speedInt = iMax(0, roundInt(s.speedKmh))
    let speedText = "\(speedInt)"
    let rawSpeedSize = strLen(speedText) >= 3 ? 64.0 : 78.0
    let speedSize = dMin(mSp(m, rawSpeedSize), rightPaneW * 0.58)
    let speedY = speedTopY + mHy(m, 54.0)

    let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac
    let speedColor = isRegen
        ? pal.emeraldHi
        : mixColor(pal.white, pal.amberHi, ctx.fx.redlineGlow * 0.65)

    canvas.drawText(
        text: speedText,
        x: rightPaneX + rightPaneW * 0.46,
        y: speedY,
        size: speedSize,
        weight: DashFontWeight.heavy,
        color: speedColor,
        align: DashTextAlign.center,
        monoDigits: true,
        glowColor: withAlpha(isRegen ? pal.emerald : pal.amber, 0.25)
    )
    canvas.drawText(
        text: "km/h",
        x: rightPaneX + rightPaneW * 0.46,
        y: speedY + speedSize * 0.52,
        size: mSp(m, 12.0),
        weight: DashFontWeight.bold,
        color: pal.dim,
        align: DashTextAlign.center,
        monoDigits: false
    )

    // 4. 紧凑功率 / 纵向 G 共用显示（整瓦 W，不缩写为 kW；无功率时切 G）
    let loadCompactSlot = DashLayoutSlot(
        rect: DashRect(
            x: rightPaneX,
            y: speedY + speedSize * 0.68,
            width: rightPaneW,
            height: mHy(m, 64.0)
        ),
        visible: true,
        scale: 0.82
    )
    drawSharedLoadReadoutWidget(
        canvas: canvas,
        slot: loadCompactSlot,
        ctx: ctx,
        pal: dashPal,
        skew: 0.0,
        showSubtitle: true
    )

    // 5. 底部遥测条（y >= 268 全宽畅通区：极速、电量、续航/均速、电压、胎压）
    let lowerTopY = dMax(mHy(m, 336.0), expandedNavRect.maxY + mHy(m, 10.0))
    let line1Y = lowerTopY + mHy(m, 16.0)
    let line2Y = lowerTopY + mHy(m, 44.0)

    let maxSpdSlot = formatSingleMetric(kind: MetricKind.maxSpeed, ctx: ctx, pal: dashPal)
    let batSlot = resolveMetricSlot(blePrimary: MetricKind.vehicleBattery, gpsFallback: MetricKind.avgSpeed, ctx: ctx, pal: dashPal)
    let tripSlot = formatSingleMetric(kind: MetricKind.tripDistance, ctx: ctx, pal: dashPal)

    var leftSummary = "极速 \(maxSpdSlot.value)  ·  里程 \(tripSlot.value) \(tripSlot.unit)"
    if let vt = ctx.battery.voltageText {
        leftSummary = "\(leftSummary)  ·  \(vt)"
    }

    canvas.drawText(
        text: leftSummary,
        x: mPx(m, 22.0),
        y: line1Y,
        size: mSp(m, 17.5),
        weight: DashFontWeight.bold,
        color: pal.silver,
        align: DashTextAlign.left,
        monoDigits: true
    )

    let hasBLEMode = s.bleConnected || (s.isSimulated && s.vehiclePowerWatts != nil)
    let rightText: String
    if hasBLEMode {
        let rangeStr: String
        if let rng = s.vehicleRangeKm {
            rangeStr = "\(fmt1(dMax(0.0, rng))) km"
        } else {
            rangeStr = "--"
        }
        rightText = "\(batSlot.label) \(batSlot.value)\(batSlot.unit)  ·  续航 \(rangeStr)"
    } else {
        rightText = "\(batSlot.label) \(batSlot.value)\(batSlot.unit)"
    }

    canvas.drawText(
        text: rightText,
        x: sp.width - mPx(m, 22.0),
        y: line1Y,
        size: mSp(m, 17.5),
        weight: DashFontWeight.bold,
        color: batSlot.color,
        align: DashTextAlign.right,
        monoDigits: true
    )

    // 紧凑无框原厂胎压（有数据时优先展示，小字号 <= 15.5pt，无数据时 0 像素隐藏）
    if hasPriorityTirePressure(ctx) {
        let tpRect = DashRect(
            x: mPx(m, 22.0),
            y: line2Y - mHy(m, 10.0),
            width: sp.width - mPx(m, 44.0),
            height: mHy(m, 22.0)
        )
        drawTirePressureWidget(canvas: canvas, rect: tpRect, ctx: ctx, pal: dashPal, showFrame: false)
    }

    canvas.restore()
}

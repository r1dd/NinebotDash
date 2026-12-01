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
// description: 导航最大化无框主题：放大主区域导航视口并融合暗角，压缩车速与整瓦功率/纵向G值到精简区域，避开顶部与右侧原生遮挡区，按需展示胎压、电量、续航与极速。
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

    // 2. 导航主视口（使用 stage.navSlot，自动避开禁区与跨屏镜像）
    let navR = stage.navSlot.rect
    drawNavViewportWidget(
        canvas: canvas,
        slot: stage.navSlot,
        slideOffsetX: stage.navSlideOffsetX,
        ctx: ctx,
        pal: dashPal,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    // 3. 紧凑车速与时间（放在主视口旁安全区内，避开右侧悬浮框禁区）
    let sideLeftX = stage.navDockedLeft
        ? dMax(navR.maxX + mWx(m, 12.0), stage.workRect.minX)
        : stage.workRect.minX
    let sideRightX = stage.navDockedLeft
        ? stage.workRect.maxX
        : dMin(navR.minX - mWx(m, 12.0), stage.workRect.maxX)
    let sideW = dMax(mPx(m, 120.0), sideRightX - sideLeftX)
    let sideMidX = sideLeftX + sideW * 0.5

    let clockSlot = formatSingleMetric(kind: MetricKind.clock, ctx: ctx, pal: dashPal)
    canvas.drawText(
        text: clockSlot.value,
        x: sideMidX,
        y: stage.workRect.minY + mHy(m, 18.0),
        size: mSp(m, 18.0),
        weight: DashFontWeight.heavy,
        color: pal.silver,
        align: DashTextAlign.center,
        monoDigits: true
    )

    let speedInt = iMax(0, roundInt(s.speedKmh))
    let speedText = "\(speedInt)"
    let rawSpeedSize = strLen(speedText) >= 3 ? 62.0 : 76.0
    let speedSize = dMin(mSp(m, rawSpeedSize), sideW * 0.56)
    let speedY = stage.workRect.minY + mHy(m, 68.0)

    let isRegen = ctx.fx.loadRegenFrac > 0.02 && ctx.fx.loadRegenFrac >= ctx.fx.loadOutFrac
    let speedColor = isRegen
        ? pal.emeraldHi
        : mixColor(pal.white, pal.amberHi, ctx.fx.redlineGlow * 0.65)

    canvas.drawText(
        text: speedText,
        x: sideMidX,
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
        x: sideMidX,
        y: speedY + speedSize * 0.50,
        size: mSp(m, 12.0),
        weight: DashFontWeight.bold,
        color: pal.dim,
        align: DashTextAlign.center,
        monoDigits: false
    )

    // 4. 紧凑功率 / 纵向 G 共用组件（使用 stage.midLoadSlot，整瓦 W / 纵向 G 自动切换）
    drawSharedLoadReadoutWidget(
        canvas: canvas,
        slot: stage.midLoadSlot,
        ctx: ctx,
        pal: dashPal,
        skew: 0.0,
        showSubtitle: true
    )

    // 5. 下部遥测区（极速、里程、电压、电量、续航与紧凑无框胎压）
    let leftR = stage.lowerLeftSlot.rect
    let rightR = stage.lowerRightSlot.rect
    let line1Y = dMax(leftR.minY + mHy(m, 14.0), mHy(m, 344.0))
    let line2Y = line1Y + mHy(m, 26.0)

    let maxSpdSlot = formatSingleMetric(kind: MetricKind.maxSpeed, ctx: ctx, pal: dashPal)
    let batSlot = resolveMetricSlot(blePrimary: MetricKind.vehicleBattery, gpsFallback: MetricKind.avgSpeed, ctx: ctx, pal: dashPal)
    let tripSlot = formatSingleMetric(kind: MetricKind.tripDistance, ctx: ctx, pal: dashPal)

    var leftSummary = "极速 \(maxSpdSlot.value)  ·  里程 \(tripSlot.value) \(tripSlot.unit)"
    if let vt = ctx.battery.voltageText {
        leftSummary = "\(leftSummary)  ·  \(vt)"
    }

    canvas.drawText(
        text: leftSummary,
        x: leftR.minX,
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
        x: rightR.maxX,
        y: line1Y,
        size: mSp(m, 17.5),
        weight: DashFontWeight.bold,
        color: batSlot.color,
        align: DashTextAlign.right,
        monoDigits: true
    )

    if hasPriorityTirePressure(ctx) {
        let tpRect = DashRect(
            x: leftR.minX,
            y: line2Y - mHy(m, 10.0),
            width: dMax(leftR.width, sp.width * 0.55),
            height: mHy(m, 22.0)
        )
        drawTirePressureWidget(canvas: canvas, rect: tpRect, ctx: ctx, pal: dashPal, showFrame: false)
    }

    canvas.restore()
}

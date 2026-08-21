package plot_example_band

@Test
func buildsExpectedPanelLayout(): Unit {
    let figure = buildFigure()
    @Expect(figure.panelCount(), 1)
}

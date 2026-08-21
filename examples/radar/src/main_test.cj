package plot_example_radar

@Test
func buildsExpectedPanelLayout(): Unit {
    let figure = buildFigure()
    @Expect(figure.panelCount(), 1)
}

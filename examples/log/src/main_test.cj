package plot_example_log

@Test
func buildsExpectedPanelLayout(): Unit {
    let figure = buildFigure()
    @Expect(figure.panelCount(), 1)
}

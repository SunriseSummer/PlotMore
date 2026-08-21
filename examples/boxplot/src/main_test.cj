package plot_example_boxplot

@Test
func buildsExpectedPanelLayout(): Unit {
    let figure = buildFigure()
    @Expect(figure.panelCount(), 1)
}

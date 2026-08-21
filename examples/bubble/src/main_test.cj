package plot_example_bubble

@Test
func buildsExpectedPanelLayout(): Unit {
    let figure = buildFigure()
    @Expect(figure.panelCount(), 1)
}

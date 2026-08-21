package plot_example_interactive

@Test
func buildsExpectedPanelLayout(): Unit {
    let figure = buildInteractiveFigure()
    @Expect(figure.panelCount(), 1)
}

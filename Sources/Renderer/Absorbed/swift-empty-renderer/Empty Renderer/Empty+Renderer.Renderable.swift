public import Empty

extension Empty: Renderer::Renderer.Renderable where Element: Renderer::Renderer.Renderable & ~Copyable {
    public static var renderer: Renderer { Renderer() }
}

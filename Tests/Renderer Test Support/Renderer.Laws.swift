public import Renderer

extension Renderer {
    public enum Laws {}
}

extension Renderer.Laws {
    public static func repeats<R: Renderer.`Protocol` & ~Copyable, Observation: Equatable>(
        _ renderer: borrowing R,
        _ input: borrowing R.Input,
        context make: () -> R.Context,
        observe: (borrowing R.Context) -> Observation
    ) -> Bool where R.Input: ~Copyable & ~Escapable, R.Context: ~Copyable {
        var first = make()
        var second = make()
        var succeededFirst = true
        var succeededSecond = true
        do throws(R.Failure) { try renderer.render(input, into: &first) } catch { succeededFirst = false }
        do throws(R.Failure) { try renderer.render(input, into: &second) } catch { succeededSecond = false }
        return succeededFirst == succeededSecond && observe(first) == observe(second)
    }

    public static func renders<Value: Renderer.Renderable & ~Copyable, Observation: Equatable>(
        _ value: borrowing Value,
        context make: () -> Value.Operation.Context,
        observe: (borrowing Value.Operation.Context) -> Observation
    ) -> Bool where Value.Operation: ~Copyable, Value.Operation.Context: ~Copyable {
        var direct = make()
        var through = make()
        var succeededDirect = true
        var succeededThrough = true
        do throws(Value.Operation.Failure) { try value.render(into: &direct) } catch { succeededDirect = false }
        do throws(Value.Operation.Failure) {
            try Value.renderer.render(value, into: &through)
        } catch {
            succeededThrough = false
        }
        return succeededDirect == succeededThrough && observe(direct) == observe(through)
    }
}

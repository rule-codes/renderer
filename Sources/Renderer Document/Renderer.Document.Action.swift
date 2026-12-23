#if Byte
    public import Byte
    public import Renderer

    extension Renderer.Document {

        public enum Action: Sendable, Hashable {
            case push(Push)
            case pop(Pop)
            case `break`(Break)
            case text(String)
            case image(source: String, alt: String)
            case attribute(set: String, value: String?)
            case `class`(add: String)
            case raw([Byte])
            case style(register: String, atRule: String?, selector: String?, pseudo: String?)
        }
    }
#endif

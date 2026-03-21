import SwiftUI
import ImageIO

struct GifView: UIViewRepresentable {
    let name: String
    
    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .clear
        imageView.clipsToBounds = true
        
        // Ensure the view can shrink/expand to fit the SwiftUI frame
        imageView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        imageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        
        // Load GIF data
        var gifData: Data?
        if let url = Bundle.main.url(forResource: name, withExtension: "gif") {
            gifData = try? Data(contentsOf: url)
        } else if let asset = NSDataAsset(name: name) {
            gifData = asset.data
        }
        
        if let data = gifData {
            imageView.image = UIImage.gifImageWithData(data)
        }
        
        return imageView
    }
    
    func updateUIView(_ uiView: UIImageView, context: Context) {}
}

extension UIImage {
    public class func gifImageWithData(_ data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        
        let count = CGImageSourceGetCount(source)
        var images = [UIImage]()
        var duration: Double = 0
        
        for i in 0..<count {
            if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                images.append(UIImage(cgImage: cgImage))
            }
            
            let delaySeconds = delayForImageAtIndex(i, source: source)
            duration += delaySeconds
        }
        
        return UIImage.animatedImage(with: images, duration: duration)
    }
    
    private class func delayForImageAtIndex(_ index: Int, source: CGImageSource) -> Double {
        var delay = 0.1
        
        let cfProperties = CGImageSourceCopyPropertiesAtIndex(source, index, nil)
        let gifProperties: CFDictionary? = unsafeBitCast(CFDictionaryGetValue(cfProperties, Unmanaged.passUnretained(kCGImagePropertyGIFDictionary).toOpaque()), to: CFDictionary?.self)
        
        if let gifProperties = gifProperties {
            var delayObject: AnyObject? = unsafeBitCast(CFDictionaryGetValue(gifProperties, Unmanaged.passUnretained(kCGImagePropertyGIFUnclampedDelayTime).toOpaque()), to: AnyObject?.self)
            
            if delayObject?.doubleValue == 0 {
                delayObject = unsafeBitCast(CFDictionaryGetValue(gifProperties, Unmanaged.passUnretained(kCGImagePropertyGIFDelayTime).toOpaque()), to: AnyObject?.self)
            }
            
            if let delayObject = delayObject as? Double, delayObject > 0 {
                delay = delayObject
            }
        }
        
        return delay
    }
}

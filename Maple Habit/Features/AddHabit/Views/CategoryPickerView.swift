import SwiftUI

struct CategoryPickerView: View {
    @Binding var selectedCategory: HabitCategory?
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            DragIndicator()
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            Text("Select Category")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 16)
            
            Divider()
                .padding(.bottom, 8)
            
            // List of Categories
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(HabitCategory.allCases) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            HStack(spacing: 16) {
                                Image(category.iconName)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(selectedCategory == category ? .black : Color(UIColor.systemGray2))
                                
                                Text(category.rawValue)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(selectedCategory == category ? .black : Color(UIColor.systemGray))
                                
                                Spacer()
                                
                                if selectedCategory == category {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.black)
                                }
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 24)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.bottom, 24)
            }
            .frame(maxHeight: 400)
            
            FullWidthButton(title: "Save") {
                isPresented = false
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
    }
}

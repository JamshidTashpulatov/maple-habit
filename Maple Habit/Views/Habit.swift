//
//  Habit.swift
//  Maple Habit
//
//  Created by Marsel Khasanov on 26/02/26.
//

import Foundation
import ComposableArchitecture

@Reducer
struct Habit {
    // 1. STATE: Данные нашей привычки
    @ObservableState
    struct State: Equatable, Identifiable {
        let id: UUID // У каждой привычки должен быть уникальный ID
        var title: String
        var description: String
        var iconName: String
        var isCompleted: Bool = false
    }

    // 2. ACTION: Что мы можем с ней сделать?
    enum Action {
        case toggleButtonTapped // Пользователь нажал на галочку
    }

    // 3. REDUCER: Как меняется State при Action?
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .toggleButtonTapped:
                // Когда нажали галочку, меняем состояние на противоположное
                state.isCompleted.toggle()
                return .none // .none значит, что нам не нужно выполнять никаких сторонних эффектов (типа запросов в сеть)
            }
        }
    }
}

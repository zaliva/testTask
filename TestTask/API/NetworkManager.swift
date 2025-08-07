import Foundation

final class NetworkService {

    static let shared = NetworkService()

    private init() {}

    func send(base64EncodedData: String, completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/posts") else {
            completion(false, "Некорректный URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "payload": base64EncodedData
        ]

        do {
            let jsonBody = try JSONSerialization.data(withJSONObject: body, options: [])
            request.httpBody = jsonBody
        } catch {
            completion(false, "Ошибка сериализации данных: \(error.localizedDescription)")
            return
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(false, "Ошибка запроса: \(error.localizedDescription)")
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(false, "Нет ответа от сервера")
                return
            }

            if (200...299).contains(httpResponse.statusCode) {
                completion(true, nil)
            } else {
                completion(false, "Код ответа: \(httpResponse.statusCode)")
            }
        }

        task.resume()
    }
}

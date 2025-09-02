//
//  wordModel.swift
//  DictionaryAPI
//
//  Created by hjagdeep on 4/17/25.
//
import Foundation
import SwiftUI

struct Word: Codable, Identifiable{
    let id: String
    let word: String
    let phonetic: String?
    let meanings: [Meaning]
    
    enum CodingKeys: String, CodingKey{
        case word, phonetic, meanings
    }
    
    init(from decoder: Decoder) throws{
        let container = try decoder.container(keyedBy: CodingKeys.self)
        word = try container.decode(String.self, forKey: .word)
        phonetic = try container.decodeIfPresent(String.self, forKey: .phonetic)
        meanings = try container.decode([Meaning].self, forKey: .meanings)
        id = UUID().uuidString
    }
}

struct Meaning: Codable, Identifiable{
    let id: String
    let partOfSpeech: String
    let definitions: [Definition]
    
    enum CodingKeys: String, CodingKey{
        case partOfSpeech, definitions
    }

    init(from decoder: Decoder) throws{
        let container = try decoder.container(keyedBy: CodingKeys.self)
        partOfSpeech = try container.decode(String.self, forKey: .partOfSpeech)
        definitions = try container.decode([Definition].self, forKey: .definitions)
        id = UUID().uuidString
    }
    
}

struct Definition: Codable, Identifiable{
    let id: String
    let definition: String
    let example: String?
    
    enum CodingKeys: String, CodingKey{
        case definition, example
    }
    
    init(from decoder: Decoder) throws{
        let container = try decoder.container(keyedBy: CodingKeys.self)
        definition = try container.decode(String.self, forKey: .definition)
        example = try container.decodeIfPresent(String.self, forKey: .example)
        id = UUID().uuidString
    }
}

class WordViewModel: ObservableObject {
    @Published var wordEntries: [Word] = []
    @Published var errorMessage: String? = nil  

    func getWordDetails(word: String){
        let urlString = "https://api.dictionaryapi.dev/api/v2/entries/en/\(word.lowercased())"
        let url = URL(string: urlString)!
        let urlSession = URLSession(configuration: .default)

        print("in details: word is \(word)")

        let jsonQuery = urlSession.dataTask(with: url) { data, response, error -> Void in
            DispatchQueue.main.async {
                self.errorMessage = nil  // Clear previous error
                self.wordEntries = []   // Clear previous entries
            }
            
            if let error = error {
                print("Error 1: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to fetch word details. Try again later."
                }
                return
            }
            
            if let data = data {
                do {
                    let decodedData = try JSONDecoder().decode([Word].self, from: data)
                    DispatchQueue.main.async {
                        self.wordEntries = decodedData
                        print("Word entries: \(self.wordEntries)")
                    }
                } catch {
                    print("error 2: \(error)")
                    DispatchQueue.main.async {
                        self.errorMessage = "The word \"\(word)\" was not recognized."
                    }
                }
            } else {
                print("error 3: data can't be read.")
                DispatchQueue.main.async {
                    self.errorMessage = "No data received from server."
                }
            }
        }
        jsonQuery.resume()
    }
}

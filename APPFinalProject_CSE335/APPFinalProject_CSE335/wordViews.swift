//
//  WordViews.swift
//  DictionaryAPI
//
//  Created by hjagdeep on 4/17/25.
//

import SwiftUI

struct WordDetailView: View {
    let entry: Word

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(entry.word.capitalized)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                if let phonetic = entry.phonetic {
                    Text("/\(phonetic)/")
                        .font(.title3)
                        .foregroundColor(.gray)
                }

                ForEach(entry.meanings) { meaning in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(meaning.partOfSpeech.capitalized)
                            .font(.headline)
                            .foregroundColor(.blue)

                        ForEach(meaning.definitions.indices, id: \.self) { index in
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(index + 1). \(meaning.definitions[index].definition)")
                                    .font(.body)

                                if let example = meaning.definitions[index].example {
                                    Text("“\(example)”")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                    }
                    .padding(.top, 12)
                }
            }
            .padding()
        }
        .navigationTitle("You searched: \(entry.word.capitalized)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct dictionaryView: View {
    @ObservedObject var viewModel: WordViewModel
    @State private var searchedEntry: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search a word: (e.g. apple)", text: $searchedEntry)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)

                Button {
                    if !searchedEntry.isEmpty {
                        viewModel.getWordDetails(word: searchedEntry)
                        print("In view: \(searchedEntry)")
                    }
                } label: {
                    Text("Search")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)

                
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
 
                if viewModel.wordEntries.isEmpty {
                    Spacer()
                    Text("No words searched yet.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Spacer()
                } else {
                    List(viewModel.wordEntries) { entry in
                        NavigationLink(destination: WordDetailView(entry: entry)) {
                            VStack(alignment: .leading) {
                                Text(entry.word.capitalized)
                                    .font(.headline)
                                Text("Tap for details")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(InsetGroupedListStyle())
                    .navigationTitle("Searched Terms:")
                }
            }
            .padding(.vertical)
        }
        .accentColor(.purple)
    }
}

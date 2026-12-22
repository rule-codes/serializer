# serializer

Use this package to write typed values into a buffer by composing serializers.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/serializer", branch: "main")`
- `.product(name: "Serializer", package: "serializer")`

## Products

- `Serializer` (library)

## Traits

- `Either`
- `Map`
- `Pair`
- `Optic`
- `Always`
- `Lazy`
- `Tagged`
- `Repetition`
- `Byte`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Serializer

- `Always.Serializer` (struct)
- `Always.Serializer.Failure` (typealias)
- `Always.Serializer.Output` (typealias)
- `Array.Serializer` (struct)
- `Array.Serializer.Failure` (typealias)
- `Array.Serializer.Output` (typealias)
- `Either.Serializer` (struct)
- `Either.Serializer.Buffer` (typealias)
- `Either.Serializer.Failure` (typealias)
- `Either.Serializer.Output` (typealias)
- `Lazy.Serializer` (struct)
- `Lazy.Serializer.Buffer` (typealias)
- `Lazy.Serializer.Output` (typealias)
- `Map.Error.Serializer` (struct)
- `Map.Error.Serializer.Buffer` (typealias)
- `Map.Error.Serializer.Failure` (typealias)
- `Map.Error.Serializer.Output` (typealias)
- `Map.Serializer` (struct)
- `Map.Serializer.Buffer` (typealias)
- `Map.Serializer.Output` (typealias)
- `Optional.Serializer` (struct)
- `Optional.Serializer.Buffer` (typealias)
- `Optional.Serializer.Failure` (typealias)
- `Optional.Serializer.Output` (typealias)
- `Pair.Serializer` (struct)
- `Pair.Serializer.Buffer` (typealias)
- `Pair.Serializer.Output` (typealias)
- `Repetition.Serializer` (struct)
- `Repetition.Serializer.Buffer` (typealias)
- `Repetition.Serializer.Failure` (typealias)
- `Repetition.Serializer.Output` (typealias)
- `Repetition.Serializer.Separated` (struct)
- `Repetition.Serializer.Separated.Buffer` (typealias)
- `Repetition.Serializer.Separated.Failure` (typealias)
- `Repetition.Serializer.Separated.Output` (typealias)
- `Serializer` (enum)
- `Serializer.Builder` (struct)
- `Serializer.Literal` (struct)
- `Serializer.Literal.Body` (typealias)
- `Serializer.Literal.Failure` (typealias)
- `Serializer.Literal.Output` (typealias)
- `Serializer.Witness` (struct)
- `Serializing` (protocol)
- `Tagged.Serializer` (struct)
- `Tagged.Serializer.Buffer` (typealias)
- `Tagged.Serializer.Failure` (typealias)
- `Tagged.Serializer.Output` (typealias)

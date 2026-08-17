defmodule GitHub.Plugin.TypedDecoderTest do
  use ExUnit.Case

  alias GitHub.Plugin.TypedDecoder

  # Stands in for a type whose module defines `__fields__/1` without a struct.
  defmodule StructlessSchema do
    def __fields__(:t), do: [name: {:string, :generic}]
  end

  describe "decode/2" do
    test "decodes a struct when the schema module is loaded" do
      Code.ensure_loaded!(GitHub.Installation.Token)

      assert %GitHub.Installation.Token{token: "ghs_abc"} =
               TypedDecoder.decode(%{"token" => "ghs_abc"}, {GitHub.Installation.Token, :t})
    end

    test "decodes a struct when the schema module has not been loaded yet" do
      unload(GitHub.Installation.Token)
      refute :erlang.module_loaded(GitHub.Installation.Token)

      assert %GitHub.Installation.Token{token: "ghs_abc"} =
               TypedDecoder.decode(%{"token" => "ghs_abc"}, {GitHub.Installation.Token, :t})
    end

    test "decodes a bare map when the module has no struct" do
      assert TypedDecoder.decode(%{"name" => "test"}, {StructlessSchema, :t}) == %{name: "test"}
    end
  end

  # Returns the module to the state it has on a cold VM, before anything has
  # referenced it. Reloaded afterwards so the rest of the suite is unaffected.
  defp unload(module) do
    on_exit(fn -> Code.ensure_loaded(module) end)

    :code.purge(module)
    :code.delete(module)
  end
end

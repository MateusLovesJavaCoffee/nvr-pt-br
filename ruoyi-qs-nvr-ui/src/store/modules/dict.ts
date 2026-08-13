interface DictItem {
  key: string
  value: any[]
}

interface DictState {
  dict: DictItem[]
}

const useDictStore = defineStore(
  'dict',
  {
    state: (): DictState => ({
      dict: []
    }),
    actions: {
      // Obter dicionário
      getDict(_key: string): any[] | null {
        if (_key == null && _key == "") {
          return null
        }
        try {
          for (let i = 0; i < this.dict.length; i++) {
            if (this.dict[i].key == _key) {
              return this.dict[i].value
            }
          }
        } catch (e) {
          return null
        }
        return null
      },
      // Configurações dicionário
      setDict(_key: string, value: any[]) {
        if (_key !== null && _key !== "") {
          this.dict.push({
            key: _key,
            value: value
          })
        }
      },
      // Excluir dicionário
      removeDict(_key: string): boolean {
        let bln = false
        try {
          for (let i = 0; i < this.dict.length; i++) {
            if (this.dict[i].key == _key) {
              this.dict.splice(i, 1)
              return true
            }
          }
        } catch (e) {
          bln = false
        }
        return bln
      },
      // Limpar dicionário
      cleanDict() {
        this.dict = []
      },
      // inicial dicionário
      initDict() {
      }
    }
  })

export default useDictStore
